# Getting Started

> [!NOTE]
> The test project wizard is not available at this time.

## Project Templates

Test project templates can be found in the `Templates` folder. All projects use
a common unit, `TemplateSuites.pas`, and those Delphi versions which support
attribute-based testing also use `TemplateAttrSuites.pas`. Those two files
showcase a few simple tests, and also serve as a simple demo.

You can change which testing engine is used by modifying the compiler directives
in the project. 

To turn on TestInsight, use the `TestInsight Project` check from the right mouse
project menu.

To turn on the console engine, use the `CONSOLE_TESTRUNNER` compiler define. If
you want to use the console engine with continuous integration or similar
automation tools, use the additional `CI` define which will automatically exit
the console application with the exit code `0` if all tests pass, or `1`
otherwise. 

If neither TestInsight or the console engine are used, the default for the GUI
engine is VCL. If you want to use the FMX engine instead, use the
`FMX_TESTRUNNER` compiler define.

If you are using a Delphi version for which a project template is not provided,
you can start by importing the project from the first appropriate older version. 

The D7 and XE4 templates only support VCL as the GUI engine, while other version
templates support both VCL and FMX as GUI engines.

> [!TIP] 
> Try running different engines in the most appropriate template project, and explore
> `TemplateSuites.pas` and `TemplateAttrSuites.pas`, to get the look and feel of 
> how NX Foundry works before you start writing your own tests.

## Creating a New Test Project

Create a new VCL or FireMonkey application and remove the auto-created form from
the project. If you want to use the test project on a non-Windows platforms,
then you must create an FMX application to ensure that you have properly
initialized the project with everything necessary to run the project on non
Windows platforms.

> [!IMPORTANT] 
> If you want to use the test project on a non-Windows platforms, you must create 
> an FMX application to ensure that you have a properly initialized project.

You can still switch between the VCL and FMX engines even if you created a
FireMonkey application. The console and TestInsight engines can also be used in
such projects.

However, you can only start with creating a console application if you don't
need GUI engines.

Copy the following code and replace the contents of the created `.dpr` file.
This is the equivalent of the code within the template projects, and you can use
compiler directives to choose which engine you want to run:

```pascal
// {$DEFINE CONSOLE_TESTRUNNER}

{$IFNDEF TESTINSIGHT}
{$IFNDEF CONSOLE_TESTRUNNER}
  {$DEFINE FMX_TESTRUNNER}
{$ENDIF}
{$ENDIF}

// {$DEFINE CI}

{$IFDEF CONSOLE_TESTRUNNER}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  System.SysUtils,
  {$IFDEF TESTINSIGHT}
  NX.Foundry.TestInsight,
  {$ELSE}
  {$IFNDEF CONSOLE_TESTRUNNER}
  {$IFDEF FMX_TESTRUNNER}
  NX.Foundry.FmxEngine,
  {$ELSE}
  NX.Foundry.VclEngine,
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
  NX.Foundry.Reporters,
  NX.Foundry.TestFramework;

{$R *.res}

begin
  // turn on or off as needed
  ReportMemoryLeaksOnShutdown := True;
  {$IFDEF TESTINSIGHT}
    Engine := TNxTestInsightEngine.Create;
  {$ELSE}
  {$IFDEF CONSOLE_TESTRUNNER}
    {$IFDEF CI}
    Engine := TNxConsoleTestEngine.Create(False);
    {$ELSE}
    Engine := TNxConsoleTestEngine.Create(True);
    {$ENDIF}
    // add as many reporters as needed
    Engine.AddReporter(TNxConsoleReporter.Create);
  {$ELSE}
    Engine := TNxGuiTestEngine.Create;
    // add as many reporters as needed
    Engine.AddReporter(TNxTestApp.Create);
  {$ENDIF}
  {$ENDIF}
  Engine.Start;
end.
```

Basically, what you need to initialize the framework is to construct the engine
and assign it to the global `Engine` variable declared in
`NX.Foundry.TestFramework`. After the engine is constructed, you also need to
construct and add at least a single reporter to the engine.

You can also create and add additional reporters if needed. There is no limit to
the number of reporters you can add. 

For instance, if you want to add an AI reporter which saves test results in an
AI-friendly JSON file, you can use:

```pascal
  Engine.AddReporter(TNxAIReporter.Create(ChangeFileExt(ParamStr(0), '.json')));
```

After you have a created a test project, you can start writing your own tests.
See [Writing Tests](WritingTests.md) to learn how to do that. 

