// Interface messages for notes.
import 'catalog.dart';

const notesMessages = <String, Msg>{
  'notes_pane.aNoteWithThatName': Msg(
    "Такая заметка уже есть",
    "A note with that name already exists",
    'notes_pane',
  ),
  'notes_pane.newNote': Msg("Новая заметка", "New note", 'notes_pane'),
  'notes_pane.note': Msg("Заметка", "Note", 'notes_pane'),
  'notes_pane.renameNote': Msg("Переименовать заметку", "Rename note", 'notes_pane'),
  'notes_pane.delete': Msg("Удалить заметку «{arg0}»?", "Delete “{arg0}”?", 'notes_pane'),
  'notes_pane.thisCannotBeUndone': Msg("Вернуть её будет нельзя.", "This cannot be undone.", 'notes_pane'),
  'notes_pane.importNoteMd': Msg("Импорт заметки (.md)", "Import note (.md)", 'notes_pane'),
  'notes_pane.noteAdded': Msg("Заметка добавлена", "Note added", 'notes_pane'),
  'notes_pane.couldNotReadFile': Msg("Не удалось прочитать файл", "Could not read file", 'notes_pane'),
  'notes_pane.exportNote': Msg("Экспорт заметки", "Export note", 'notes_pane'),
  'notes_pane.noteSaved': Msg("Заметка сохранена", "Note saved", 'notes_pane'),
  'notes_pane.couldNotSaveFile': Msg("Не удалось сохранить файл", "Could not save file", 'notes_pane'),
  'notes_pane.new': Msg("Новая", "New", 'notes_pane'),
  'notes_pane.importMd': Msg("Импорт .md", "Import .md", 'notes_pane'),
  'notes_pane.useNotesForScriptDetails': Msg(
    "Здесь можно вести свои записи: описания своих скриптов и функций («модулей»), координаты, памятки.\n\nЗаметки — обычные файлы .md, их можно импортировать и выгружать. Они добавляются в «Промпт для ИИ», так что нейросеть узнает о ваших функциях.",
    "Use notes for script details, coordinates and functions. Notes are included in the AI prompt.",
    'notes_pane',
  ),
  'notes_pane.actions': Msg("Действия", "Actions", 'notes_pane'),
  'notes_pane.rename': Msg("Переименовать", "Rename", 'notes_pane'),
  'notes_pane.exportMd': Msg("Экспорт в .md", "Export .md", 'notes_pane'),
  'notes_pane.notesFolder': Msg("Папка заметок", "Notes folder", 'notes_pane'),
  'notes_pane.createANoteOrImport': Msg(
    "Создайте заметку или импортируйте файл .md",
    "Create a note or import a Markdown file",
    'notes_pane',
  ),
};
