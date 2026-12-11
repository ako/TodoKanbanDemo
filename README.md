# Todo Kanban (Mendix)

A small Mendix 11.17 app to manage tasks on a kanban board, built with the Mendix CLI.

## What's in it

- **Domain model** (`Todo` module): a `Task` with Title (required), Description, Priority (Low / Medium / High),
  Due date, and Status (To do / In progress / Done).
- **Task board** (`Todo.Task_Overview`, the home page): three columns, one per status. Each card shows the
  title, the priority and the due date (when it has one). Buttons move a card to the next or previous column.
- **Task pop-up** (`Todo.Task_NewEdit`): create, edit or delete a task.
- **Microflows**: `ACT_Task_MoveToToDo`, `ACT_Task_MoveToInProgress`, `ACT_Task_MoveToDone`.

Security is at the prototype level (`CheckNothing`), so the app opens without signing in.

## Run it

Install the Mendix CLI and a JDK 25, then:

```bash
curl -fsSL https://artifacts.rnd.mendix.com/mendix-cli/channels/install.sh | sh
mendix toolchain download 11.17.0
mendix run-app TodoKanban.mpr
```

Open http://localhost:8080/. You can also open `TodoKanban.mpr` in Studio Pro 11.17.

`scripts/build-kanban.scm` is the Mendix CLI script that built the model on the blank template.
