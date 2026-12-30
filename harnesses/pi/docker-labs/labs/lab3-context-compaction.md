# Lab 3: Context Compaction & Long Conversations

## Objective

Experience automatic context compaction and learn how to manually guide what is preserved.

## What You Will Learn

- When and why Pi compacts older history
- The difference between the full transcript on disk and the context sent to the model
- Using `/compact` with custom instructions

## Step-by-Step Guide

### 1. Generate a longer conversation

Start Pi and ask it to perform several sequential tasks that produce a reasonable amount of history (e.g., create several files, summarize them, then ask follow-up questions).

### 2. Force a compaction (or wait for automatic trigger)

Inside the session:

```
/compact Keep the list of files we created and any important design decisions. Drop routine tool output.
```

### 3. Continue the conversation

Ask a question that depends on earlier context:

```
Remind me which files we created and what each one contains.
```

Observe that the model still has the essential information even if raw tool results were summarized.

### 4. Compare with the full transcript

Use Pi’s built-in commands:

```
/tree
```

or export the session to inspect the original entries that remain on disk.

## Conclusion

You discovered that Pi automatically summarizes older parts of a conversation when the context window fills, keeping recent messages verbatim. The full original transcript is never deleted from disk, so you can always search or branch later. The `/compact [instructions]` command gives you explicit control over what the summary preserves. This mechanism is what enables multi-hour or multi-day coding sessions without hitting hard context limits, while still allowing the model to reason about the overall project history.
