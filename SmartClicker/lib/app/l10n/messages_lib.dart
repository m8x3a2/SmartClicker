// Interface messages for lib.
import 'catalog.dart';

const applicationMessages = <String, Msg>{
  'main.scriptStillRunning': Msg("Скрипт ещё работает", "Script still running", 'main'),
  'main.closingSmartclickerWillStopAnd': Msg(
    "«{arg0}» сейчас выполняется (может быть, ждёт нужного времени). Если закрыть программу, он остановится, а в истории запуск будет отмечен как «прерван: программа закрыта».",
    "Closing SmartClicker will stop “{arg0}” and mark the run as interrupted.",
    'main',
  ),
  'main.keepOpen': Msg("Не закрывать", "Keep open", 'main'),
  'main.stopAndClose': Msg("Остановить и закрыть", "Stop and close", 'main'),
  'main.unsavedScripts': Msg("Есть несохранённые скрипты", "Unsaved scripts", 'main'),
  'main.unsaved': Msg("Не сохранены:\n\n{arg0}", "Unsaved:\n\n{arg0}", 'main'),
  'main.discard': Msg("Не сохранять", "Discard", 'main'),
  'main.saveAll': Msg("Сохранить всё", "Save all", 'main'),
};
