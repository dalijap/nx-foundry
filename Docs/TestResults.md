# Test Results

When running a test suite, each individual test case is assigned a status. These
statuses are represented by specific colors and symbols in the test runner UI,
to help you quickly identify the health of your code. When running in the
console, a single letter is used to show the status of each individual test as
the test run progresses.

## Individual Test Statuses

| Status   | Letter | Color  | Symbol | Meaning                      |
|----------|--------|--------|--------|------------------------------|
| skipped  | -      | white  | ⚪    | Test was skipped             |
| passed   | .      | green  | 🟢 ✓  | Test passed                  |
| empty    | ?      | yellow | ⚠️ !  | No assertions / empty test   |
| ignored  | I      | gray   | ⚫ !  | Test was ignored             |
| leaked   | L      | blue   | 🔵 !  | Resource leak detected       |
| failed   | F      | red    | 🔴 !  | Assertion failed             |
| errored  | E      | red    | 🔴 ✕  | Unexpected error / exception |
| timeout  | T      | purple | 🟣 !  | Test timed out               |

## Summary Status

The Summary Status provides a high-level overview of the entire test suite
execution. Rather than simply counting successes, the summary uses a
hierarchical logic to determine the worst-case outcome. 

The runner evaluates the results in a specific priority order. The first
condition met determines the final summary. If no issues are found, the suite is
marked as **Passed**.

### Summary Outcome Hierarchy

The summary status is calculated following this priority (from highest to lowest
priority):

1.  **Skipped**: No tests were executed, or all tests were skipped.
2.  **Timeout**: One or more tests exceeded the allowed time limit.
3.  **Errored**: One or more tests encountered an unhandled exception.
4.  **Failed**: One or more tests failed an assertion.
5.  **Leaked**: One or more tests resulted in a resource leak.
6.  **Ignored**: One or more tests were explicitly ignored.
7.  **Empty**: One or more tests executed successfully but contained no assertions.
8.  **Passed**: Every test in the suite passed successfully with no errors,
    leaks, or warnings.

> [!TIP]
> **Note:** Because the summary follows a hierarchy, a single "Error" will make 
> the entire suite report as **Error**, even if hundreds of other tests passed 
> successfully. This ensures that critical failures are never masked by successful tests.

