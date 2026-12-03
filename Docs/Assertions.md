# Assertions

Probably the most distinguishing feature of the NX Foundry framework, compared
to other frameworks like DUnit and DUnitX, is how the test assertion is done:

**DUnit**

```pascal
procedure TestTCalculator.TestAdd;
var
  ReturnValue: Integer;
begin
  ReturnValue := 3 + 2;
  CheckEquals(5, ReturnValue);
end;
```

**DUnitX**

```pascal
procedure TestTCalculator.TestAdd;
var
  ReturnValue: Integer;
begin
  ReturnValue := 3 + 2;
  Assert.AreEqual(5, ReturnValue);
end;
```

Even DUnit and DUnitX have significant differences. The various DUnit `Check`
methods are all part of the `TAbstractTest` class from which `TTestCase`
descends from, while DUnitX has a dedicated Assert class which holds a
collection of all assertion methods. 

But overall, calling either one of those follows the same pattern. You are
calling a single method to which you pass multiple parameters. For most of those
calls, that means passing the expected value and the returned value, and some
other parameters depending on what you are checking.

Instead of traditional method calls which take all necessary parameters at once,
NX Foundry uses a fluent interface style (method chaining) for writing
assertions to make the code more readable. The chain starts from the standalone
`Expect()` functions, which return an interface reference allowing method
chaining.

While having standalone functions make look like a more primitive, unorganized
approach, this exact lack of organization is the actual advantage:

**NX Foundry**

```pascal
procedure TestTCalculator.TestAdd;
var
  ReturnValue: Integer;
begin
  ReturnValue := 3 + 2;
  Expect(ReturnValue).EqualTo(5);
end;
```

Standalone functions and their associated fluent interfaces are easier to extend
with support for custom types, while keeping the same uniform naming for those
extensions.

But the more important advantage in day-to-day work is taking a single
parameter: the returned value we want to compare with some expected one. The
verification is then done through a fluid interface specifically constructed for
that type.

Each standalone `Expect` function is matched with a specific fluent interface
and its implementation class. `Expect` functions are extremely simple, as they
merely construct an appropriate class and return the instance. And then all
other functionality is contained within the returned instance. 

Having a single parameter avoids a whole range of compiler ambiguity problems,
which are possible when the compiler needs to evaluate multiple parameters.
Since the expected values usually come in the form of literals, their
interpretation by the compiler may be different from the one you actually need. 

And when the ambiguity happens, the only way out is typecasting those literals,
and that significantly reduces the readability of test code.

That does not mean a single-parameter overload won't have any problems with
ambiguous calls. Indeed, for some compiler versions and some comparisons,
`Expect` needs to have an additional suffix. For instance, `ExpectDateTime` in
older Delphi versions. But for such types, you would also need a differently
named `Check` or `Assert` method anyway.

> [!IMPORTANT] 
> Pass the returned value you are testing to the `Expect` function, as this will 
> ensure the construction of the appropriate fluent interface class.

The fluent interfaces resposible for the actual assertions and failing the test
may differ, depending on the type they are expected to verify. What is common to
all of them is the presence of `IsNot` or `DoesNot` operators, which negate the
outcome of the assertion, and which can be combined with actual assertion
methods to give the desired outcome.

For instance, if you want to assert that `ReturnValue` must be `EqualTo` `5`,
you would write the following code:

```pascal
  Expect(ReturnValue).EqualTo(5);
```

But if you would want to assert that `ReturnValue` must *not* be `EqualTo` `5`,
you would add `IsNot` before calling the assertion method `EqualTo`:

```pascal
  Expect(ReturnValue).IsNot.EqualTo(5);
```

For the time being, the provided fluent interfaces have only the most simple
assertions available, but it is planned to extend that support with additional
assertion methods for existing types, and adding more supported types out of the
box.

So right now if you want to assert something not available, you would have to
write a Boolean expression and then assert the Boolean value itself. This is
similar to how more complex assertions are done in other unit testing
frameworks.

For example, if you want to assert that `ReturnValue` is greater than `5`, you
would have to write:

```pascal
  Expect(ReturnValue > 5).IsTrue;
```

Most of the types support the `EqualTo` assertion method, to which you pass
expected value, and an optional custom message which will be additionally
displayed in case of assertion failure. 

A typical example is the fluent interface for integer values:

```pascal
  IExpectInt32 = interface
    function IsNot: IExpectInt32;
    function EqualTo(const Expected: Integer; const Msg: string = ''): IExpectInt32;
  end;
```

`IExpectInt32` is an identifier invisible to test writers, and you don't need to
know the names of the interfaces, nor their implementing classes, when writing
test cases. The `Expect` overloads will take care of using the most appropriate
one.

## Expecting exceptions

There are two ways you can verify raising exceptions. The first is by calling
`ExpectThrows` and passing the expected exception class in your test method. If
the expected exception was not raised in the test method, the test will fail:

```pascal
begin
  ExpectThrows(EIntOverflow);
  ...
end;
```

Another way is passing any kind of parameterless procedure (standalone
procedure, method, or anonymous method) to the `ExpectProcedure` function, and
using a fluent interface to assert the result of its execution:

```pascal
begin
  ExpectProcedure(
    procedure
    begin
      ...
    end).Throw(EIntOverflow);
  ...
end;
```

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `ExpectThrows(Expected)`          | Starts expecting an exception in the code which follows.     |
| `ExpectProcedure(Proc)`           | Fluent entry point for a parameterless `Proc` procedure.     |
| `DoesNot`                         | Negates the assertion. Must be called before the assertion.  |
| `Throw(ExpectedException, Msg)`   | Asserts that `Proc` will raise `ExpectedException`.          |
| `ThrowAny(Msg)`                   | Asserts that `Proc` will raise any kind of exception.        |


## `Boolean`

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` Boolean value.           |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |
| `IsFalse(Msg)`                    | Asserts that `Actual` is False.                              |
| `IsTrue(Msg)`                     | Asserts that `Actual` is True.                               |


## Integers

Overloads for the following types: `Integer`, `UInt32`, `Int64`, `UInt64`

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` integer value.           |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |


## Floating-point

Overloads for the following types: `Single`, `Double`

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` floating-point value.    |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |
| `EqualTo(Expected, Epsilon, Msg)` | Asserts that `Actual` approximately matches `Expected`.      |


## Currency

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)` (from XE up)     | Fluent entry point for the `Actual` Currency value.          |
| `ExpectCurrency(Actual)`          | Fluent entry point for the `Actual` Currency value.          |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |


## `TDateTime`

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)` (from XE up)     | Fluent entry point for the `Actual` date time value.         |
| `ExpectDateTime(Actual)`          | Fluent entry point for the `Actual` date time value.         |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |

## Characters

Overloads for the following types: `Char`, `AnsiChar`, `WideChar`. The available overloads differ between Unicode and non-Unicode Delphi versions.

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` character value.         |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |

## Strings

Overloads for the following types: `string`, `AnsiString`, `UTF8String`,
`WideString`. The available overloads differ between Unicode and non-Unicode Delphi
versions.

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` string value.            |
| `ExpectAnsiString(Actual)`        | Fluent entry point for the `Actual` AnsiString value.        |
| `ExpectUtf8String(Actual)`        | Fluent entry point for the `Actual` Utf8String value.        |
| `ExpectWideString(Actual)`        | Fluent entry point for the`Actual` WideString value.         |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |
| `Empty(Msg)`                      | Asserts that `Actual` string is empty.                       |


## Objects

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` object reference.        |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `Null(Msg)`                       | Asserts that `Actual` is not `nil`.                          |
| `Same(Expected, Msg)`             | Asserts that `Actual` and `Expected` are the same instance.  |
| `InstanceOf(aClass, Msg)`         | Asserts that `Actual` object class is `aClass`.              |
| `DescendantOf(aClass, Msg)`       | Asserts that `Actual` object is or inherits from `aClass`.   |


## Interfaces

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` interface reference.     |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `Null(Msg)`                       | Asserts that `Actual` is not `nil`.                          |
| `Same(Expected, Msg)`             | Asserts that `Actual` and `Expected` are the same instance.  |


## Variants

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` variant value.           |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `Null(Msg)`                       | Asserts that `Actual` is not null.                           |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |


## Memory 

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` pointer.                 |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `Same(Expected, Msg)`             | Asserts that `Actual` and `Expected` point to same memory.   |
| `EqualTo(Expected, Size, Msg)`    | Asserts that content of memory locations matches.            |


## TBytes 

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `Expect(Actual)`                  | Fluent entry point for the `Actual` TBytes reference.        |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that content of `Actual` matches the `Expected`.     |


## Generic Value Types

| Method                            | Description                                                  |
| :-------------------------------- | :----------------------------------------------------------- |
| `ExpectT.(Actual)<T: record>`     | Fluent entry point for the `Actual` value.                   |
| `IsNot`                           | Negates the assertion. Must be called before the assertion.  |
| `EqualTo(Expected, Msg)`          | Asserts that `Actual` matches the `Expected` value.          |



