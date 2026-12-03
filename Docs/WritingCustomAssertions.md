# Writing Custom Assertions

Due to the simplicity of its design, writing custom assertions for types which
are not covered by the existing `Expect` methods is rather simple.

Assertions require three parts: the fluent interface, its implementing class,
and a standalone `Expect` method which will construct and return the fluent
interface instance. Don't forget to mark `Expect` with the `overload` directive. 

How your fluent interface will look and which kinds of assertions it will offer,
is completely up to you. 

Assertions are located in the `NX.Foundry` unit, and you can also use existing
ones as examples on how to write your own.

I will explain the necessary parts you need, using integer assertion as an
example.

First we need the fluent interface declaration:

```pascal
  IExpectInt32 = interface
    function IsNot: IExpectInt32;
    function EqualTo(const Expected: Integer; const Msg: string = ''): IExpectInt32;
  end;
```

Now, using a fluent interface is not a requirement. For instance, the `EqualTo`
function returns `Self`, even though at this moment it is the last method in the
chain you could possibly call, and it could be a simple procedure. I merely made
it a function to make future extensions easier to write.

`IsNot` is used as a negation operator, and if you use it, it will create a
fluent interface call chain.

For instance:

```pascal
  Expect(ReturnValue).IsNot.EqualTo(5);
```

However, if you don't like such chaining, you are free to write separate
methods: `EqualTo` and `NotEqualTo`. These names are just examples, you can use
any names you like. And those methods don't have to be functions.

In that case, your assertion code would look like:

```pascal
  Expect(ReturnValue).NotEqualTo(5);
```

Next, you will need a class which implements the fluent (or not) interface:

```pascal
  TExpectInt32 = class(TExpectBase, IExpectInt32)
  private
    fValue: Integer;
  public
    constructor Create(const Value: Integer);
    function IsNot: IExpectInt32;
    function EqualTo(const Expected: Integer; const Msg: string = ''): IExpectInt32;
  end;
```

The class needs to have a constructor to which you will pass the actual value
you will get passed by the `Expect` function.

`TExpectBase` is just a common ancestor which defines an `fNot` Boolean field
and a `GetObj` function which returns the implementing object. `GetObj` is
internally used for self-testing the NX Foundry framework.

`fNot` is used in combination with the `IsNot` operator, and if you want to have
such an operator, you can use `TExpectBase` as your starting point, but you can
also write the whole `TExpect...` implementation starting from any
reference-counted base class.

The implementation of `TExpectInt32` is as follows:

```pascal
constructor TExpectInt32.Create(const Value: Integer);
begin
  fNot := False;
  fValue := Value;
end;

function TExpectInt32.IsNot: IExpectInt32;
begin
  fNot := True;
  Result := Self;
end;

function TExpectInt32.EqualTo(const Expected: Integer; const Msg: string = ''): IExpectInt32;
var
  Passed: Boolean;
begin
  NxExpect.DoExpect;

  Passed := fValue = Expected;
  if fNot then
    Passed := not Passed;
  if not Passed then
    NxExpect.FailEqualTo(fNot, IntToStr(fValue), IntToStr(Expected), Msg);
end;
```

As you can see. the constructor is simple, and it only initializes internal
fields. `fIsNot` does not have to be explicitly initialized because the default
value of any Boolean field in a class will be `False`, but explicitly writing it
makes it easier to see how it is used in further code. Also, if you happen to
fiddle with custom memory managers, they might or might not zero-initialize
instance memory, so I am playing it safe here, since this is a part of the test
framework which really needs to work properly.

The `IsNot` method simply sets `fNot` to True. You can also write this to merely
flip the current value in the field. 

> [!IMPORTANT] 
> Make sure you return Self from fluent interface functions, or chaining further 
> methods will crash.

`EqualTo` is where the actual assertion lives, and it needs more detailed
coverage. 

The first call, `NxExpect.DoExpect`, is used to tell the testing framework that
some assertion method was called and that the test is not empty. If you forget
to call that, assertions which don't fail will be shown with the **Empty**
status instead of **Passed**.

Next is the actual assertion logic. In this case, it is checking if the actual
value stored in the `fValue` field matches the passed `Expected` parameter.
Since we are dealing with integers here, a simple equality comparison is enough:

```pascal
  Passed := fValue = Expected;
```

After we have the assertion result stored in the `Passed` Boolean, we will flip
the result of the assertion. If you choose not to implement such an operator,
then you would just omit such code:

```pascal
  if fNot then
    Passed := not Passed;
```

And at last, if the assertion is `not Passed`, we should fail the test. We can
do that simply by raising an `ETestFailure` exception, but the `NxExpect` class
holds a plethora of helpful class functions which make that part easier: 

```pascal
  if not Passed then
    NxExpect.FailEqualTo(fNot, IntToStr(fValue), IntToStr(Expected), Msg);
```

If none of the provided `Fail...` templates work for you, you can simply call
`NxExpect.Fail` with the message you want to show to the user.

And as a last step, you need to write the `Expect` function overload as the
starting point of your fluent assertion interface:

```pascal
function Expect(const Actual: Integer): IExpectInt32;
begin
  Result := TExpectInt32.Create(Actual);
end;
```

Now, if you don't like fluent interfaces and these kinds of assertions, you
don't have to follow that pattern, and you can organize your assertions any way
you like.

The only thing you need is the logic shown within the `EqualTo` method. How you
will write out and organize that logic is completely up to you.

