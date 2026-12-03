# Attribute-Based Testing

> [!NOTE] 
> Attribute-based testing is only supported from Delphi version 2010.

Attributes give you additional options for marking tests, as well as providing
a set of test cases for the same method. 

> [!IMPORTANT] 
> To avoid collisions with regular discovery which uses published methods, 
> attribute-based test discovery requires methods to have **public** visibility.

## `[Test]` Attribute

This attribute will mark a public, parameterless method for test discovery.
Using the `[Test]` attribute before method declaration is equivalent of
declaring the method as published in terms of test discovery.

Each test method must be marked with its own `[Test]` attribute.

```pascal
type
  TestAttr = class(TNxTestCase)
  public
    [Test]
    procedure TestSuccess;
    [Test]
    procedure TestEmpty;
  end;
```

## `[TestCase]` Attribute

This attribute marks the public method with parameters for test discovery and
allows you to define parameters which will be passed to the test method when
invoked during the test run. Each method can have one or more `[TestCase(...)]`
attributes attached, and each one represents an individual test case which will
be executed independently.

You can provide data using two different approaches: passing values directly, or
using a delimited string which will be parsed first.

For instance:

```pascal
    [TestCase(5, 2, 3)]
    [TestCase(Parsed, '5, 2, 3')]
    procedure TestSum(Expected, a, b: Integer);
```

When defining parameters with the `[TestCase]` attribute, the number of
parameters must match the number and the order of parameters declared in the
test method. If the number of parameters or their types does not match, the test
case will fail with an error.


### Direct Parameter Passing

Directly passing a value is the preferred method, as it gives you some
compile-time safety and prevents possible conversion errors. However, the number
of parameters you can pass, their types, and their order are also constrained by
predefined, overloaded constructors declared for the `[TestCase]` attribute.

At the moment, the supported number of parameters is up to eight for string
types, and up to six for other types, and all parameters must be of the same
type.

It is planned to add additional overloads with mixed parameter types. If the
provided overloads don't satisfy your use case, you can use a parsable,
delimited string instead; or use the `[TestCaseProvider]` attribute, which gives
you more flexibility for providing data to test methods with parameters; or
extend the `TestCaseAttribute` class and adapt it to your own needs. 

When making your own constructor overloads, you need to initialize the following
fields:

+ `fName: string` - stores the test name, where empty string will result in an
  automatic name
+ `fValues: TArray<TValue>` - stores an array of values which will be passed as
  parameters to the test methods during its invocation

### Parsing Parameters

Defining parsable data is done by passing the `Parsed` enumeration value,
followed by a string holding delimited parameter values, and optionally a
character used as a delimiter. Parsed values will be trimmed before conversion.

```pascal
    [TestCase(Parsed, '6; 3; 3', ';')]
```

Parsed values will be trimmed, and if the parameter type is not a string, they
will be converted to the appropriate type through the `NxRtti.Converter`
interface:

```pascal
  INxValueConverter = interface
    function Convert(const aValue: string; aType: TRttiType): TValue;
  end;
```

The default converter is a very simple one, and if you need more functionality
and type support, you can write your own implementation and assign it to the
`NxRtti.Converter` property during test project setup.

### Test Case Names

Each test case will be independently run and also shown in the GUI engine as a
separate test case, and the name of the test case will be automatically combined
from the test method name and the parameter values.

Instead of having parameter values as a name, you can also give a custom name to
each test case. To do that, use the `Named` enumeration as the first parameter
in the attribute declaration, followed by a name string: 

```pascal
    [TestCase(Named, 'Sum 5', 5, 2, 3)]
```

### Example

The following example defines five different test cases for the same `TestSum`
method, which takes three integer numbers as parameters:

```pascal
type
  TestAttr = class(TNxTestCase)
  public
    [TestCase(5, 2, 3)]
    [TestCase(6, 3, 3)]
    [TestCase(Named, 'Sum 5', 5, 2, 3)]
    [TestCase(Named, 'Sum 5 Parsed', Parsed, '5, 2, 3')]
    [TestCase(Parsed, '6; 3; 3', ';')]
    procedure TestSum(Expected, a, b: Integer);
  end;

procedure TestAttr.TestSum(Expected, a, b: Integer);
var
  ReturnValue: Integer;
begin
  ReturnValue := a + b;
  Expect(ReturnValue).EqualTo(Expected);
end;
```

## `[TestCaseProvider]` Attribute

When your test data is more complex, needs to be reused across multiple test
classes or test methods, or the data itself consumes a lot of memory, you can
use a data provider. 

A provider method must be a static class function with the following signature:

```pascal
class function Provider(aIndex: Integer): TArray<TValue>; static;
```

You can have internal providers, declared within the test class where they are
used, or external providers declared in some other class. If defined within the
same class, you need to specify only a provider function name, but if it is
defined in an outside class, you need to also specify the class. You can also
have multiple providers defined for the same test method.

Internal provider:

```pascal
    [TestCaseProvider('AddData')]
```

External provider:

```pascal
    [TestCaseProvider(Provider, 'AddData')]
```

### The Provider Pattern: The `aIndex` Mechanism

The `aIndex` parameter in the provider function determines whether the function
is running in discovery mode, or gives the index of the currently running test
case.

During test discovery, the provider function will be called with the value `-1`,
and the provider function needs to return an array of strings wrapped in
`TValue`- The length of the returned array determines the number of test cases
(`n`) defined by that provider function, and returned strings will be used as
test case names. If any particular `TValue` is empty or holds an empty string,
then the test case will be named by its order.

During a test run, for each test case index `0`..`n-1`, the provider function
will be called with a particular index value, and you should return a
`TArray<TValue>` holding values for that test case, which will then be passed to
the test method. Those values live only temporarily, during the execution of
that particular test case, and you can freely allocate large amounts of data if
needed.

Similarly to the `[TestCase]` attribute, the number of returned values must
match the number of test method parameters and their types, otherwise the test
will fail with an error:

```pascal
type
  Provider = class
  public
    class function AddData(aIndex: Integer): TArray<TValue>; static;
  end;

  TestAttr = class(TNxTestCase)
  public
    class function AddData(aIndex: Integer): TArray<TValue>; static;
    [TestCaseProvider(Provider, 'AddData')]
    [TestCaseProvider('AddData')]
    procedure TestSum(Expected, a, b: Integer);
  end;

class function Provider.AddData(aIndex: Integer): TArray<TValue>;
begin
  Result := nil;
  case aIndex of
    -1 : // returns test case names and length is used to specify the number of test cases
      begin
        SetLength(Result, 1);
      end;
    0 :
      begin
        SetLength(Result, 3);
        Result[0] := 10;
        Result[1] := 5;
        Result[2] := 5;
      end;
  end;
end;

class function TestAttr.AddData(aIndex: Integer): TArray<TValue>;
begin
  Result := nil;
  case aIndex of
    -1 : // returns test case names and length is used to specify number of test cases
      begin
        SetLength(Result, 2);
        Result[0] := 'First';
        Result[1] := 'Second';
      end;
    0 :
      begin
        SetLength(Result, 3);
        Result[0] := 5;
        Result[1] := 2;
        Result[2] := 3;
      end;
    1 :
      begin
        SetLength(Result, 3);
        Result[0] := 6;
        Result[1] := 3;
        Result[2] := 3;
      end;
  end;
end;
```

## Overview

| Attribute                 | Best Use Case      | Key Feature                            |
| :------------------------ | :----------------- | :------------------------------------- |
| `[Test]`                  | Simple logic       | No parameters                          |
| `[TestCase, ...]`         | Small, static sets | Quick and easy, no type conversions    |
| `[TestCase(Parsed, ...)]` | Many parameters    | Delimited strings, type conversions    |
| `[TestCaseProvider]`      | Custom/large data  | Test case data is generated on the fly |

