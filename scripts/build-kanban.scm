;; Builds the Todo Kanban app on the blank template.
(rename! 'MyFirstModule "Todo")

(add-domain!
  '(domain Todo
     (entities
       (Task (attributes
               (Title String 200)
               (Description String 2000)
               (Status Enumeration Todo.ENUM_TaskStatus (default "ToDo"))
               (Priority Enumeration Todo.ENUM_TaskPriority (default "Medium"))
               (DueDate DateTime (localize #f)))))
     (enumerations
       (ENUM_TaskStatus (ToDo "To do") (InProgress "In progress") (Done "Done"))
       (ENUM_TaskPriority (Low "Low") (Medium "Medium") (High "High")))))
(add-validation-rule! 'Todo.Task 'Title 'required "Give the task a title.")
(layout-domain-model! (unit 'DomainModel 'Todo))

(define (todo-move-flow name value)
  (create-microflow! 'Todo
    `(microflow ,name
       (parameter Task Todo.Task)
       (1 change Task (set Todo.Task.Status ,(string-append "Todo.ENUM_TaskStatus." value)) (commit) (refresh))
       (2 end))))
(todo-move-flow 'ACT_Task_MoveToToDo "ToDo")
(todo-move-flow 'ACT_Task_MoveToInProgress "InProgress")
(todo-move-flow 'ACT_Task_MoveToDone "Done")

;; Pop-up to create and edit a task.
(create-page! 'Todo 'Task_NewEdit 'Atlas_Core.PopupLayout
  '(title "Task")
  '(parameter Task Todo.Task)
  (layout-grid 'taskGrid
    (layout-grid-row
      (layout-grid-column 12
        (data-view 'taskDataView (parameter-source "Task" 'Todo.Task)
          (text-box 'titleTextBox 'Todo.Task.Title)
          (text-area 'descriptionTextArea 'Todo.Task.Description)
          (radio-buttons 'priorityRadio 'Todo.Task.Priority)
          (date-picker 'dueDatePicker 'Todo.Task.DueDate)
          (radio-buttons 'statusRadio 'Todo.Task.Status)
          'footer
          (action-button 'saveButton "Save task" (save-action) 'Primary)
          (action-button 'cancelButton "Cancel" (cancel-action))
          (action-button 'deleteButton "Delete" (delete-action) 'Danger))))))

;; One card per task, with the buttons that move it to a neighbouring column.
(define (todo-card prefix buttons)
  (apply container
    (string->symbol (string-append prefix "Card"))
    (dynamic-text (string->symbol (string-append prefix "Title")) "{1}" 'Todo.Task.Title 'H5)
    (dynamic-text (string->symbol (string-append prefix "Priority")) "Priority: {1}" 'Todo.Task.Priority 'Paragraph)
    (dynamic-text (string->symbol (string-append prefix "Due")) "Due {1}" 'Todo.Task.DueDate 'Paragraph)
    (action-button (string->symbol (string-append prefix "EditButton")) "Edit"
      (show-page-action 'Todo.Task_NewEdit))
    buttons))

(define (todo-column prefix caption status buttons)
  (layout-grid-column 4
    (container (string->symbol (string-append prefix "Column"))
      (dynamic-text (string->symbol (string-append prefix "Heading")) caption 'H4)
      (list-view (string->symbol (string-append prefix "List"))
        (database-source 'Todo.Task (string-append "[Status = '" status "']")
          '(sort Todo.Task.DueDate) '(sort Todo.Task.Title))
        (todo-card prefix buttons)))))

(create-page! 'Todo 'Task_Overview 'Atlas_Core.Atlas_TopBar
  '(title "Task board")
  (layout-grid 'boardGrid
    (layout-grid-row
      (layout-grid-column -1 (dynamic-text 'boardTitle "Task board" 'H1))
      (layout-grid-column -2
        (action-button 'newTaskButton "New task" (create-object-action 'Todo.Task 'Todo.Task_NewEdit) 'Primary)))
    (layout-grid-row
      (todo-column "todo" "To do" "ToDo"
        (list (action-button 'todoStartButton "Start" (microflow-action 'Todo.ACT_Task_MoveToInProgress))))
      (todo-column "progress" "In progress" "InProgress"
        (list (action-button 'progressBackButton "Back to to do" (microflow-action 'Todo.ACT_Task_MoveToToDo))
              (action-button 'progressDoneButton "Done" (microflow-action 'Todo.ACT_Task_MoveToDone) 'Success)))
      (todo-column "done" "Done" "Done"
        (list (action-button 'doneReopenButton "Reopen" (microflow-action 'Todo.ACT_Task_MoveToInProgress)))))))

(set-home-page! 'Responsive 'Todo.Task_Overview)
(set-menu-item-target! 'Responsive "Home" 'Todo.Task_Overview)

;; Polish: card styling, icons, hide an empty due date, index for the sort.
(define (todo-design! page name entries)
  (transform! (car (select (widget page name) (selector DivContainer (part appearance))))
    (lambda (root)
      (with root 'designProperties (append (part root 'designProperties) entries)))))
(for-each
  (lambda (prefix)
    (todo-design! 'Todo.Task_Overview (string-append prefix "Column")
      '((DesignPropertyValue (key "Background color") (value (CustomDesignPropertyValue (value "Background Secondary"))))
        (DesignPropertyValue (key "Border radius") (value (OptionDesignPropertyValue (option "Medium"))))))
    (todo-design! 'Todo.Task_Overview (string-append prefix "Card")
      '((DesignPropertyValue (key "Card style") (value (ToggleDesignPropertyValue)))))
    (set-widget! (widget 'Todo.Task_Overview (string-append prefix "Due")) '(visible "$currentObject/DueDate != empty"))
    (set-widget! (widget 'Todo.Task_Overview (string-append prefix "EditButton")) '(icon pencil)))
  '("todo" "progress" "done"))
(set-widget! (widget 'Todo.Task_Overview "newTaskButton") '(icon add))
(set-widget! (widget 'Todo.Task_Overview "todoStartButton") '(icon chevron-right))
(set-widget! (widget 'Todo.Task_Overview "progressBackButton") '(icon chevron-left))
(set-widget! (widget 'Todo.Task_Overview "progressDoneButton") '(icon checkmark))
(set-widget! (widget 'Todo.Task_Overview "doneReopenButton") '(icon refresh))
(set-widget! (widget 'Todo.Task_NewEdit "saveButton") '(icon floppy-disk))
(set-widget! (widget 'Todo.Task_NewEdit "deleteButton") '(icon trash-can))
(add-index! 'Todo.Task 'Todo.Task.DueDate)
(remove-element! 'Todo.Home_Web)

(list (diagnostics-of 'Todo 'error)
      (domain-view 'Todo)
      (page-view 'Todo.Task_Overview)
      (navigation-view))
