# Lab 5: Editing Previous Responses

## Objective

Learn how to modify an earlier assistant reply and continue the conversation with the edited version as history.

## What You Will Learn

- Community extensions that rewrite session history
- Creating branches vs. in-place edits
- Why this is useful for correcting model mistakes or steering long sessions

## Step-by-Step Guide

### 1. Install a session-editing extension

Inside a Pi session:

```
/install npm:@maxdai/pi-session-modify
```

(or the alternative `pi-edit-session-in-place`).

Reload if necessary (`/reload`).

### 2. Generate a reply you want to change

Ask Pi something that produces a clear response, for example:

```
Write a short function that reverses a string.
```

### 3. Edit the previous response

```
/psm-edit
```

Select the assistant message, change the code or explanation, and save.

### 4. Continue the conversation

Ask a follow-up that depends on the edited reply:

```
Now add type annotations and a docstring to that function.
```

The model will treat your edited version as the previous turn.

### 5. Inspect the tree (optional)

```
/tree
```

You will usually see a new branch containing your edited history while the original remains available.

## Conclusion

You discovered that Pi’s session model is a tree, not a linear log. Community extensions such as `@maxdai/pi-session-modify` let you rewrite an earlier assistant message, reload the session, and continue as if the model had originally produced the corrected output. This is extremely useful for fixing hallucinations, refining generated code, or steering a long-running agent without discarding the entire conversation. The original history is preserved, so you can always switch branches later.
