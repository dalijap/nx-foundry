# Using `Expect` with DUnit

You can use the `NX.Foundry` unit independently from the rest of the testing
framework.

This allows you to use [additions](Additions.md) like `NxAutoRelease` and
`RunAsync` with any other testing framework.

You can also use the `Expect` methods with DUnit, provided that you define the
`DUNIT` conditional symbol in such a test project. If you want to exclusively
use `Expect` functions with DUnit, you can merely uncomment `{$DEFINE DUNIT}` at
the beginning of the `NX.Foundry` unit.

When you do that, the failing test will raise the exception which DUnit expects
for failing tests, and it will easily recognize failing tests.

However, there is a bit more going behind the curtain in every testing framework
besides raising a particular exception in case of test failure. Some features,
like the ability to detect empty tests, or monitoring expected exceptions
require some other adaptations in the framework classes.

If you want to be able to detect empty tests with DUnit while using `Expect`
methods, or you want to use `ExpectThrows` to expect exceptions, or you want to
use the built-in `AutoPool` instance, then you will also have to include
`NX.Foundry.DUnit` to your DUnit tests.

So in every unit with test cases, your `uses` clause would have to be extended
with the following: 

```pascal
uses
  ...
  TestFramework,
  NX.Foundry,
  NX.Foundry.DUnit;
```

> [!IMPORTANT] 
> Make sure that NX.Foundry.DUnit is included after TestFramework, so that `TTestCase` 
> resolves to an alias declared in `NX.Foundry.DUnit`. You can also use `TNxTestCase`, 
> in which case the order in the `uses` clause is not important anymore.

