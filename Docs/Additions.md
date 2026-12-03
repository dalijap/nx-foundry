# Helpful Additions

## AutoPool

Each `TNxTestCase` instance creates and manages its own `AutoPool` instance,
which can be used for automatic management and cleanup of manually managed
objects constructed during test execution.

This makes test code cleaner, and avoids adding unecessary `try..finally`
blocks.

Usage is simple: You just call `AutoPool.Add` and pass the object reference.
Added objects will be released after the test's `TearDown` runs:

```pascal
procedure TestBar.TestPool;
var
  Bar: TObject;
begin
  Bar := TObject.Create;
  AutoPool.Add(Bar);
  Expect(Bar).IsNot.Null;
end;
```

You can use `AutoPool` in a similar manner within `SetUp` method, so that manual
cleanup in `TearDown` won't be needed:

```pascal
procedure TestTCalculator.SetUp;
begin
  inherited;
  Sut := TCalculator.Create;
  AutoPool.Add(Sut); 
end;
```

`AutoPool.Clear` is automatically called after the test's `TearDown` completes,
but you can also call it within your test code at specific points where you
might need to release previously added objects. 

Having a dedicated `AutoPool` instance for each test case makes it more robust,
and minimizes possible interferences with other test cases.

> [!IMPORTANT] 
> `AutoPool` does not nil the references of managed objects, and it is not thread-safe.

If you need to use `AutoPool` in a test scenario where multiple threads can
simultanously call `Add` or `Clear`, you cannot use the same `AutoPool` instance
without adding some locking or synchronization mechanism. 

A better solution in such cases is using a new `AutoPool` instance in each
thread, or if you need to manage only a single object within a thread, using a
dedicated single-instance wrapper.

Those are exposed as static functions within the `NX.Foundry.NxAutoRelease`
class:

```pascal
  NxAutoRelease = class
  public
    class function New(aInstance: TObject): IInterface; static; 
    class function NewPool: INxAutoReleasePool; static; 
  end;
```

`NewPool` returns a new pool instance and you will need a reference in order to
use it. Pools are reference-counted and will be automatically released when
going out of scope, releasing all managed objects at that point.

`New` is a single-object wrapper, and you can rely on an implicit hidden
reference to that wrapper to autorelease it once it goes out of scope. If you
need to release the managed instance sooner, you will have to store the returned
interface reference and `nil` the variable when you want to release the wrapped
object:

```pascal
procedure TestBar.TestAutoRelease;
var
  Bar: TObject;
begin
  Bar := TObject.Create;
  NxAutoRelease.New(Bar);
  ...
end; // Bar will be released in method epilogue
```

or

```pascal
procedure TestBar.TestAutoRelease;
var
  Bar: TObject;
  AutoRelease: IInterface;
begin
  Bar := TObject.Create;
  AutoRelease := NxAutoRelease.New(Bar);
  ...
  AutoRelease := nil; // Bar will be released at this point
  ...
end; 
```


## RunAsync

Another useful extension are `RunAsync` functions, which allow you to more
easily run single or multiple methods in a background thread and wait for their
completion, before the test code continues execution. You can also specify a
custom timeout for the waiting period. If the wait times out, the test will fail
with the timeout message.

This allows progressing of the test run, and having a meaningful test result
which tells you what happened if some code does not finish on time. However,
timeout is only a singal to the test engine, and it will not stop the running
thread. If the thread is still running at the point when test cleanup is
initiated, the cleanup might destroy resources which are still being used by the
thread. This can also cause some other unexpected errors and can have negative
impact on further tests.

If you see that some tests which follow a timed-out or errored test also
unxepectedly fail, or run much longer than anticipated, skip running the
initially failing tests to make sure their failure is not the actual cause of
problems in subsequent tests.

Keep in mind that test project is still a single application using some shared
resources, and memory corruption which happens in one test can easily impact the
rest of the application and other tests.

Timed-out tests will also cause a memory leak of the threads used to run code
asnychronously, even if they don't cause other noticable issues. 

If the timed-out task eventually completes without causing any problems during
test teardown, then the only consequence will be a small thread memory leak, and
possibly a longer running time for tests which follow the timed-out test.

`RunAsync` uses dedicated threads it creates for running asynchronous code, and
does not use `TTask` from the Parallel Programming Library in Delphi versions
where those are available. This means it won't interfere with tests and code
which are using the PPL on their own.

You can pass any kind of parameterless procedural type to `RunAsync`: a
standalone procedure, a method, or an anonymous method. This makes it compatible
with all Delphi versions NX Foundry supports.

```pascal
  RunAsync(
    procedure
    begin
      Sleep(500);
    end, 1000);
```

There are two variants of `RunAsync`: One where you can pass a single procedure,
and one where you can pass multiple procedures. 

**`RunAsync` Parameters**:

+ a procedure or array of procedures (methods, or anonymous methods)
+ an optional timeout in miliseconds - default value is 30 seconds
+ an optional Boolean - the default `True` value raises a timeout exception and
  fails the test, `False` does nothing 
+ an optional custom failure message in case of a timeout

