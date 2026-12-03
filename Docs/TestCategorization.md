# Test Categorization

## Categories

NX Foundry provides mechanisms for organizing tests into categories, which
allows you to group tests based on some additional characteristics, like
"Smoke", "Integration", "Slow", or similar. Combined with filtering,
categorization allows you to run only a specific set of tests based on their
category.

There are two ways to categorize tests: by calling the appropriate
categorization methods in `NxTestRegistry`, or by using attributes.
`NxTestRegistry` allows test categorization on all Delphi versions supported by
NX Foundry, while attributes require Delphi versions with compiler support for
attributes, which means Delphi 2010 and newer. Regardless of the approach used,
you can categorize individual test methods or the whole test class.

### `NxTestRegistry.CategorizeTests` and `NxTestRegistry.CategorizeTest`  

Calls to the `NxTestRegistry` categorization methods should be made before the
test engine's `Start` is called. Commonly you will want to do that following the
test registration calls in the `initialization` section.

To categorize a single test, you can use `CategorizeTest`, to which you need to
pass the test case class and a pointer to the specific method you want to
categorize, followed by a category name, or array of category names if you want
to put the test method into multiple categories at once.

Using a pointer instead of a name looks a bit awkward, but it gives compile-time
safety.

```pascal
  NxTestRegistry.RegisterTests(TestFoo);
  NxTestRegistry.CategorizeTest(TestFoo, @TestFoo.TestSuccess, 'Smoke');
  NxTestRegistry.CategorizeTest(TestFoo, @TestFoo.TestService, ['Integration', 'Slow']);
```

You can also categorize the whole test class, and all specified test categories
will be applies to all test methods within that class.

```pascal
  NxTestRegistry.RegisterTests(TestFoo);
  NxTestRegistry.CategorizeTest(TestFoo, 'Smoke');

  NxTestRegistry.RegisterTests(TestBar);
  NxTestRegistry.CategorizeTest(TestBar, ['Integration', 'Slow']);
```

### `[Category(...)]` Attribute

In Delphi versions which support attributes, you can also use the
`[Category(...)]` attribute to categorize tests or whole test classes. If you
want to put a method into multiple categories, you will have to add separate
`Category` attributes for each category:

```pascal
type
  TestFoo = class(TNxTestCase)
  public
    [Category('Smoke')] 
    [TestCase(5, 2, 3)]
    procedure TestSum(Expected, a, b: Integer);
  published
    [Category('Smoke')]
    procedure TestSuccess;
    [Category('Integration')]
    [Category('Slow')]
    procedure TestService;
  end;
```

```pascal
type
  [Category('Slow')] // all tests will be in the Slow category
  TestFoo = class(TNxTestCase)
  public
    [TestCase(5, 2, 3)]
    procedure TestSum(Expected, a, b: Integer);
  published
    procedure TestSuccess;
    [Category('Integration')] // TestService will be in both the Slow and Integration categories
    procedure TestService;
  end;
```


## Filtering Tests

If you are running tests through the GUI engine, you will be able to see all
test categories found in the test project on the left sidebar. There you can
also choose filtering options:

+ No category filtering
+ Test in any category
+ Test in all categories
+ Test in no categories

![Filtering](Filtering.png)

When you turn on category filtering, it will be applied on top of test
selection. If you use `Run All`, that means only filtered tests will run, and if
you use `Run Selected`, only tests which are both selected and which satisfy the
filter condition will be run. 

> [!NOTE] 
> Filtering categorized tests currently only works in GUI engines. Support
> for filtering will be added to console engines at a later time.


## Ignoring Tests

Ignoring tests is similar to test categorization, with one significant
difference. Ignored tests will not run at all, regardless of the filters used,
and will also be counted in the test summary. Furthermore, if all other tests
pass, then the outcome of the whole test run will not be **Passed**, but
**Ignored**. 

Ignoring tests is useful for temporarily disabling some tests which fail and
need to be fixed, but you don't want them to get in a way of some more current
work. This is a better approach than commenting out some of the tests, where you
can easily forget about particular flaws in your codebase. Ignored tests give
you the option to safely put some work on the side and still be reminded that
not all is peachy in your codebase.

Just like with test categorization, you have two options to ignore individual
test methods or the whole test class, and you can do that either through
`NxTestRegistry`, which works on all supported Delphi versions, or by using
attributes, which work only on Delphi 2010 or newer versions.

### `NxTestRegistry.IgnoreTests` and `NxTestRegistry.IgnoreTest`  

Similarly to categorization, ignoring tests can be done by calling the
`IgnoreTest` or `IgnoreTests` class methods in the `NxTestRegistry`, and again,
those need to be called before the test engine's `Start` is called:

```pascal
  NxTestRegistry.RegisterTests(TestFoo);
  NxTestRegistry.IgnoreTest(TestFoo, @TestFoo.TestIgnored);
  NxTestRegistry.RegisterTests(TestIgnored);
  NxTestRegistry.IgnoreTests(TestIgnored);
```

### `[Ignore]` Attribute

In Delphi versions which support attributes, you can also use the `[Ignore]`
attribute: 

```pascal
type
  TestFoo = class(TNxTestCase)
  published
    [Ignore] // only TestIgnored will be ignored
    procedure TestIgnored;
    procedure TestSuccess;
  end;
```

```pascal
type
  [Ignore] // all methods in this test class will be ignored
  TestIgnored = class(TNxTestCase)
  published
    procedure TestIgnoredFirst;
    procedure TestIgnoredSecond;
  end;
```
