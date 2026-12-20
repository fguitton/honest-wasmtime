#![cfg(all(
    feature = "component-model-memory64-only",
    feature = "cranelift",
    feature = "wat"
))]

use wasmtime::component::{Component, Linker, Val};
use wasmtime::{Config, Engine, Result, Store, WasmFeatures};

fn closed_engine() -> Result<Engine> {
    let mut config = Config::new();
    config.wasm_features(WasmFeatures::CM64, true);
    config.signals_based_traps(false);
    Engine::new(&config)
}

#[test]
fn owned_limiter_bounds_memory64_growth() -> Result<()> {
    use wasmtime::{Instance, Module, StoreLimitsBuilder};

    let engine = closed_engine()?;
    let mut store = Store::new(&engine, ());
    store.limiter_owned(
        StoreLimitsBuilder::new()
            .memory_size(2 * 65536)
            .memories(1)
            .build(),
    );
    // The memory count applies to definitions at module instantiation.
    let module = Module::new(&engine, r#"(module (memory (export "mem") i64 1))"#)?;
    let instance = Instance::new(&mut store, &module, &[])?;
    let memory = instance.get_memory(&mut store, "mem").unwrap();
    assert_eq!(memory.grow(&mut store, 1)?, 1);
    assert!(memory.grow(&mut store, 1).is_err());
    assert_eq!(memory.size(&store), 2);
    let err = Instance::new(&mut store, &module, &[]).unwrap_err();
    assert!(format!("{err:?}").contains("memory count too high at 2"));
    Ok(())
}

#[test]
fn rejects_memory32_core_modules() -> Result<()> {
    let engine = closed_engine()?;
    let error = engine
        .precompile_component(b"(component (core module (memory 1)))")
        .expect_err("the closed profile must reject memory32");
    assert!(format!("{error:?}").contains("requires unshared memory64"));
    Ok(())
}

#[test]
#[cfg(target_pointer_width = "64")]
fn pointer_pair_above_four_gib() {
    use wasmtime_environ::component::CanonicalAbiInfo;
    let mut offset = (1usize << 32) + 1;
    let field = CanonicalAbiInfo::POINTER_PAIR.host_next_field_size(&mut offset);
    assert_eq!(field, (1usize << 32) + 8);
    assert_eq!(offset, field + 16);
}

#[test]
fn typed_and_dynamic_string_round_trip() -> Result<()> {
    let engine = closed_engine()?;
    let image = engine.precompile_component(
        br#"(component
            (core module $m
                (memory (export "memory") i64 1)
                (func (export "alloc") (param i64 i64 i64 i64) (result i64)
                    i64.const 64)
                (func (export "echo") (param i64 i64) (result i64)
                    (i64.store (i64.const 0) (local.get 0))
                    (i64.store (i64.const 8) (local.get 1))
                    i64.const 0))
            (core instance $i (instantiate $m))
            (func (export "echo") (param "input" string) (result string)
                (canon lift (core func $i "echo")
                    (memory (core memory $i "memory")) (realloc (core func $i "alloc")))))"#,
    )?;
    // SAFETY: the unchanged bytes were compiled by this engine above.
    let component = unsafe { Component::deserialize(&engine, &image)? };
    let mut store = Store::new(&engine, ());
    let instance = Linker::new(&engine).instantiate(&mut store, &component)?;
    let echo = instance.get_typed_func::<(String,), (String,)>(&mut store, "echo")?;
    let input = String::from("αβγ");
    assert_eq!(echo.call(&mut store, (input.clone(),))?, (input,));

    let echo = instance.get_func(&mut store, "echo").unwrap();
    let mut result = [Val::Bool(false)];
    echo.call(&mut store, &[Val::String("dynamic".into())], &mut result)?;
    assert!(matches!(&result[0], Val::String(s) if s == "dynamic"));
    Ok(())
}

// Upstream's seven dynamic-Val amplification cases, with 64-bit canonical ABI
// list headers. Records and variants must charge host allocation, not only the
// compact guest field widths. No WASI or asynchronous component feature is used.
#[test]
fn hostcall_fuel_accounts_for_memory64_val_allocations() -> Result<()> {
    let engine = closed_engine()?;
    let component = Component::new(&engine, include_str!("memory64_hostcall_fuel.wat"))?;
    for name in ["f1", "f2", "f3", "f4", "f5", "f6", "f7"] {
        for limited in [false, true] {
            let mut store = Store::new(&engine, ());
            if limited {
                store.set_hostcall_fuel(1000);
            }
            let instance = Linker::new(&engine).instantiate(&mut store, &component)?;
            let function = instance.get_func(&mut store, name).unwrap();
            let mut results = [Val::Bool(false)];
            let result = function.call(&mut store, &[], &mut results);
            if limited {
                let error = result.expect_err("host allocation amplification must exhaust fuel");
                assert!(format!("{error:?}").contains("fuel"), "{name}: {error:?}");
            } else {
                result?;
                assert!(matches!(&results[0], Val::List(values) if values.len() == 10));
            }
        }
    }
    Ok(())
}

// Reserve sparse address space and touch only the final page. Both the
// returned list header and the nested canonical allocations live above 4 GiB.
#[test]
#[cfg(all(target_pointer_width = "64", target_os = "linux", not(miri)))]
fn nested_allocations_above_four_gib() -> Result<()> {
    use wasmtime::component::{ComponentType, Lift, Lower};

    #[derive(ComponentType, Lower, Lift, Clone, Debug, PartialEq)]
    #[component(record)]
    struct Entry {
        token: u8,
        label: Option<String>,
    }

    let engine = closed_engine()?;
    let component = Component::new(
        &engine,
        r#"(component
            (core module $m
                (memory (export "memory") i64 65537)
                (global $next (mut i64) (i64.const 0x100000040))
                (func (export "alloc") (param i64 i64 i64 i64) (result i64)
                    global.get $next
                    (global.set $next (i64.add (global.get $next) (i64.const 256))))
                (func (export "echo") (param i64 i64) (result i64)
                    (if (i64.le_u (local.get 0) (i64.const 0xffffffff)) (then unreachable))
                    (if (i64.le_u (i64.load offset=16 (local.get 0)) (i64.const 0xffffffff))
                        (then unreachable))
                    (i64.store (i64.const 0x100000000) (local.get 0))
                    (i64.store (i64.const 0x100000008) (local.get 1))
                    i64.const 0x100000000))
            (core instance $i (instantiate $m))
            (type $r (record (field "token" u8) (field "label" (option string))))
            (export $entry "entry" (type $r))
            (func (export "echo") (param "input" (list $entry)) (result (list $entry))
                (canon lift (core func $i "echo")
                    (memory (core memory $i "memory")) (realloc (core func $i "alloc")))))"#,
    )?;
    let mut store = Store::new(&engine, ());
    let instance = Linker::new(&engine).instantiate(&mut store, &component)?;
    let echo = instance.get_typed_func::<(Vec<Entry>,), (Vec<Entry>,)>(&mut store, "echo")?;
    let input = vec![
        Entry {
            token: 7,
            label: Some("above".into()),
        },
        Entry {
            token: 8,
            label: None,
        },
    ];
    assert_eq!(echo.call(&mut store, (input.clone(),))?, (input,));

    let echo = instance.get_func(&mut store, "echo").unwrap();
    let input = Val::List(vec![Val::Record(vec![
        ("token".into(), Val::U8(9)),
        (
            "label".into(),
            Val::Option(Some(Box::new(Val::String("high".into())))),
        ),
    ])]);
    let mut result = [Val::Bool(false)];
    echo.call(&mut store, std::slice::from_ref(&input), &mut result)?;
    assert_eq!(result, [input]);
    Ok(())
}

// Dynamic growth charges one unit per page after success. The grow
// can change memory even when the following fuel check traps. A refused
// request skips this deferred charge and leaves the original size intact.
#[test]
fn dynamic_growth_fuel_boundary() -> Result<()> {
    use wasmtime::{Instance, Module, Trap};

    let mut config = Config::new();
    config
        .signals_based_traps(false)
        .consume_fuel(true)
        .epoch_interruption(true);
    let engine = Engine::new(&config)?;
    let bytes = engine.precompile_module(
        br#"(module
            (memory (export "memory") i64 1 2)
            (func (export "grow") (param i32) (result i64)
                (memory.grow (i64.extend_i32_u (local.get 0)))))"#,
    )?;
    // SAFETY: this engine compiled these unchanged bytes above.
    let module = unsafe { Module::deserialize(&engine, &bytes)? };
    for (pages, expected, size) in [(1, 1, 2), (128, -1, 1)] {
        for budget in [3_u64, 4, 5, 6] {
            let mut store = Store::new(&engine, ());
            store.set_epoch_deadline(1);
            store.set_fuel(budget)?;
            let instance = Instance::new(&mut store, &module, &[])?;
            let memory = instance.get_memory(&mut store, "memory").unwrap();
            let grow = instance.get_typed_func::<i32, i64>(&mut store, "grow")?;
            let result = grow.call(&mut store, pages);
            if pages == 1 && budget <= 5 {
                assert!(matches!(
                    result.unwrap_err().downcast_ref::<Trap>(),
                    Some(Trap::OutOfFuel)
                ));
                assert_eq!(memory.size(&store), 2);
            } else {
                assert_eq!(result?, expected);
                assert_eq!(memory.size(&store), size);
                let cost = if pages == 1 { 5 } else { 4 };
                assert_eq!(store.get_fuel()?, budget.saturating_sub(cost));
            }
        }
    }
    Ok(())
}
