# Test Engines

There are four engines provided by default. 

## Console

Console engine has two working modes, based on a Boolean parameter passed to the
engine constructor: 

If the passed parameter is `True`, the engine will pause at the end of a test
run, and wait for you to press the [ENTER] key. This makes it easier to use for
testing while you are writing code in the IDE and testing.

If the passed parameter is `False`, the engine will exit after the test run is
completed, with the exit code `0` if all tests passed or the exit code `1` if
some of the tests failed. 

The default console engine will write out the results of the tests as they are
running, marked with a single letter. See [Test Results](TestResults.md).

After the test run completes, it will show a summary of the whole test run,
followed by a list of test cases which had some problem:

![Console Test Engine](Console.png)

If you are using the console engine in combination with an AI or continuous
integration, you should also attach additional reporters to the engine, which
will save the results into a file in a format of your preference.

For instance, for AI, you can use the provided `TNxAIReporter`m which saves the
result in an AI-friendly JSON file:

```pascal
Engine.AddReporter(TNxAIReporter.Create(ChangeFileExt(ParamStr(0), '.json')));
```

At this time, the number of provided reporters is rather small, but new formats
will be added with time. You can also very easily write your own reporters for
any format you need. See [Writing Custom Reporters](WritingCustomReporters.md).

## FMX

The FireMonkey test engine allows you to run your tests in a user-friendly
interface across all platforms: Windows, macOS, iOS, Android. This engine also
allows you to filter, and run tests selectively multiple times in a row, without
restarting the application. 

The FMX engine is only supported on newer Delphi versions (tested on 10.3 and
newer versions), and you might find issues if you try running it on older
variants of the FireMonkey framework.

![FireMonkey Test Engine](Filtering.png)

You can use this engine for testing code which uses the FMX framework.

## VCL

The VCL test engine is similar in functionality to the FireMonkey one, but it
supports all Delphi versions from Delphi 7. And of course, it runs only on
Windows platforms.

![VCL Test Engine](VCL.png)

You can use this engine for testing code which uses the VCL framework.

## TestInsight

NX Foundry also supports working with TestInsight:

![TestInsight Engine](TestInsight.png)
