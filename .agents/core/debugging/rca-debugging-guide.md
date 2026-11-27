# Root Cause Analysis (RCA) & Incident Debugging Playbook

## 1. Systematic 5-Step Debugging Methodology

### Step 1: Capture & Reproduce
* Never attempt to fix a defect without a 100% deterministic reproduction.
* Create a minimal reproduction script or a failing automated unit/integration test.
* Collect exact environment details: OS, runtime version, dependency lockfile, inputs, stack traces.

### Step 2: Binary Search & Isolation
* Isolate variables: Bisect recent Git commits (`git bisect`) to pinpoint when the bug was introduced.
* Divide and conquer: Isolate whether the bug originates in presentation, domain logic, database, or network.

### Step 3: Root Cause Analysis (The 5 Whys)
* Distinguish between the **symptom** and the **root cause**.
* Ask "Why" 5 times until reaching the systemic failure (e.g., missing validation boundary, lack of concurrency lock, stale cache).

### Step 4: Fix with Regression Guard
* Implement the fix in the minimal required scope.
* Verify the reproduction test passes.
* Verify the entire existing test suite remains green.

### Step 5: Post-Mortem & Systemic Prevention
* What automated lint rule, type constraint, or architectural gate would have prevented this bug at compile/build time?
* Update documentation, types, or tests to make this class of defect impossible in the future.
