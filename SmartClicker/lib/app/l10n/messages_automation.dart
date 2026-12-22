// Interface messages for automation.
import 'catalog.dart';

const automationMessages = <String, Msg>{
  'autorun.whenGainsFocus': Msg(
    "когда окно «{arg0}» становится активным",
    "when “{arg0}” gains focus",
    'autorun',
  ),
  'autorun.whenStarts': Msg("когда запускается «{arg0}»", "when “{arg0}” starts", 'autorun'),
  'autorun.stopOnFocusLoss': Msg("; остановить, когда окно не активно", ", stop on focus loss", 'autorun'),
  'autorun.stopWhenTheProgramCloses': Msg(
    "; остановить, когда программа закрыта",
    ", stop when the program closes",
    'autorun',
  ),
  'autorun.pauseWhileUnfocused': Msg("; пауза, пока окно не активно", ", pause while unfocused", 'autorun'),
  'file_watch.whenChanges': Msg("когда меняется «{arg0}»", "when “{arg0}” changes", 'file_watch'),
  'file_watch.whenInBecomesTrue': Msg(
    "когда в «{arg0}» значение «{arg1}» становится «да»",
    "when “{arg1}” in “{arg0}” becomes true",
    'file_watch',
  ),
  'file_watch.askFirst': Msg("; сначала спросить", ", ask first", 'file_watch'),
  'file_watch.dryRun': Msg("; в тестовом режиме (без кликов)", ", dry run", 'file_watch'),
  'file_watch.atMostOnceEveryS': Msg(
    "{arg0}{arg1}; не чаще раза в {arg2} с",
    "{arg0}{arg1}, at most once every {arg2} s",
    'file_watch',
  ),
  'game_guard.whileRunsIfClosesLimit': Msg(
    "пока работает «{arg0}»: если {arg1} закроется{arg2} — {arg3}; не больше {arg4} раз в час",
    "while “{arg0}” runs, if {arg1} closes{arg2}, {arg3}. Limit {arg4} per hour.",
    'game_guard',
  ),
  'game_guard.orStopsRespondingForS': Msg(
    " или не отвечает дольше {arg0} с",
    " or stops responding for {arg0} s",
    'game_guard',
  ),
  'game_guard.stopScriptAndNotify': Msg(
    "остановить скрипт и сообщить",
    "stop script and notify",
    'game_guard',
  ),
  'game_guard.restartAndRunTheScript': Msg(
    "запустить снова, через {arg0} с после появления окна — скрипт",
    "restart and run the script {arg0} s after the window opens",
    'game_guard',
  ),
  'game_guard.closed': Msg("{arg0} закрылась", "{arg0} closed", 'game_guard'),
  'game_guard.unresponsiveForS': Msg(
    "{arg0} не отвечает {arg1} с",
    "{arg0} unresponsive for {arg1} s",
    'game_guard',
  ),
  'game_guard.hasNoRestartCommand': Msg(
    "{arg0}; как её запустить, не указано",
    "{arg0} has no restart command",
    'game_guard',
  ),
  'game_guard.reachedRestartsThisHour': Msg(
    "{arg0}; за час уже {arg1} перезапуска — сдаюсь",
    "{arg0} reached {arg1} restarts this hour",
    'game_guard',
  ),
  'game_guard.starting': Msg("запуск {arg0}", "starting {arg0}", 'game_guard'),
  'game_guard.didNotStartWithinMin': Msg(
    "{arg0} не запустилась за {arg1} мин",
    "{arg0} did not start within {arg1} min",
    'game_guard',
  ),
  'game_guard.isRunningAgain': Msg("{arg0} снова работает", "{arg0} is running again", 'game_guard'),
};
