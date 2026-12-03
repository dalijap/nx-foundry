# Writing Tests

Now that you have set up your test project, let's dive into how to actually
write your first test cases.

Similarly to the DUnit and DUnitX testing frameworks, tests in NX Foundry are
organized into classes. This structure allows you to group related test
scenarios together and share setup/teardown logic.

> [!NOTE]
> This section is compatible with all supported Delphi versions, from Delphi 7 onward.

## Defining and Registering Test Cases

A test case is a method defined within a class that inherits from `TNxTestCase`.

For the test runner to discover your tests, the test methods must follow two
simple rules:

1. They must be in the `published` section of the class.
2. They must take **no parameters**.

Simply defining a class is not enough. You must manually register your test
class with the framework using `NxTestRegistry.RegisterTests`. This is typically
done in the `initialization` section of your unit. 

> [!IMPORTANT]
> If you forget to register your class, your tests will not be discovered, and 
> the test runner will report that no tests were found.

This approach is similar to the one used in DUnit. 

Besides using parameterless published methods for test discovery, NX Foundry
also supports [attribute-based testing](AttributeBasedTesting.md), where you can
use attributes to mark test methods and define test case values. 

Regardless of whether you use published methods or attributes, you still need to
register each class with the `NxTestRegistry`.

### The Test Class Structure

Here is a complete example of a test class containing various test scenarios:

```pascal
type
  TestFoo = class(TNxTestCase)
  published
    procedure TestSuccess;
    procedure TestNone;
    procedure TestFail;
    procedure TestError;
  end;

procedure TestFoo.TestSuccess;
var
  ReturnValue: Integer;
begin
  ReturnValue := 5;
  // Assertion 
  Expect(ReturnValue).EqualTo(5);
end;

procedure TestFoo.TestNone;
var
  ReturnValue: Integer;
begin
  ReturnValue := 5;
  // No assertion means the test will be marked as empty
end;

procedure TestFoo.TestFail;
var
  ReturnValue: string;
begin
  ReturnValue := 'foo';
  // Assertion which will fail the test
  Expect(ReturnValue).EqualTo('abc');
end;

procedure TestFoo.TestError;
begin
  // This will trigger a test error due to an unhandled exception
  raise EUnexpected.Create('Something happened');
end;

initialization
  NxTestRegistry.RegisterTests(TestFoo);
end.
```

For a full list of available `Expect` functions and available assertions, see
[Assertions](Assertions.md).

For more information on test outcomes, see [Test Results](TestResults.md).

## SetUp and TearDown Methods

For common initialization/finalization code which will run before and after each
test case is executed, you can override the `SetUp` and `TearDown` methods. This
reduces the amount of repeated setup code within each test case. If you need to
create additional manually managed object instances within each test case, you
can also use `AutoPool` for easier management of those instances. You can also
use `AutoPool` within the `SetUp` method and skip the manual `TearDown` process.
See [Additions](Additions.md). 

```pascal
  TestTCalculator = class(TNxTestCase)
  private
    Sut: TCalculator;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAdd;
    procedure TestMultiply;
  end;

procedure TestTCalculator.SetUp;
begin
  inherited;
  Sut := TCalculator.Create;
end;

procedure TestTCalculator.TearDown;
begin
  FreeAndNil(Sut);
  inherited;
end;

procedure TestTCalculator.TestAdd;
var
  ReturnValue: Integer;
begin
  ReturnValue := Sut.Add(2, 3);
  Expect(ReturnValue).EqualTo(5);
end;

procedure TestTCalculator.TestMultiply;
var
  ReturnValue: Integer;
begin
  ReturnValue := Sut.Multiply(2, 3);
  Expect(ReturnValue).EqualTo(6);
end;
```


