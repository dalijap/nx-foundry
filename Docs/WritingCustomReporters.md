# Writing Custom Reporters

If the already provided reporters don't fully satisfy your reporting needs, you
can easily write your own reporters.

All you need to do is implement the following simple interface from
`NX.Foundry.TestFramework`:

```pascal
  INxTestReporter = interface
    ['{ECAF30DA-A9D4-4C82-9E2B-F27887394B9F}']
    // start and end of whole test run
    procedure OnRunStart(const aTest: INxTest; aTotalCount: Integer);
    procedure OnRunEnds(const aTest: INxTest; const aSummary: INxTestSummary);

    // start and end of a test suite
    procedure OnSuiteStart(const aTest: INxTest);
    procedure OnSuiteEnds(const aTest: INxTest; const aSummary: INxTestSummary);

    // start and end of an individual test
    procedure OnTestStart(const aTest: INxTest);
    procedure OnTestEnds(const aTest: INxTest; const aResult: INxTestResult);

    // not implemented yet
    procedure OnStatus(const aTest: INxTest; const aStatusMsg: string);
  end;
```
For most reporters, you will actually need only one: `OnRunEnds`, which runs at
the end of a test run.

While you can implement said interface starting from any reference-counted base
class, the `NX.Foundry.Reporters` unit also holds some helpful ingredients to
make them faster. 

You can use `TNxBaseReporter` as a starting point. It has all the required
methods with empty implementations, so you can easily override only the ones you
actually need.

There is also a useful fluent interface, `INxReportBuilder`, and a few
implementing classes, which make writing report data easier. For instance, the
AI reporter was implemented in less than 60 lines of code.

You can use existing reporters as examples of how to write your own. 

