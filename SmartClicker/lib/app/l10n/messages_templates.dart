// Interface messages for templates.
import 'catalog.dart';

const templatesMessages = <String, Msg>{
  'script_templates.stopWithTheStopKey': Msg(
    "// {arg0}\n{arg1}\n// Остановить — клавиша стопа (по умолчанию F12).\n",
    "// {arg0}\n{arg1}\n// Stop with the stop key (F12 by default).\n",
    'script_templates',
  ),
  'script_templates.newScriptWaitSClick': Msg(
    "// Новый скрипт\n\nwait(1s)\nclick(50%, 50%)\n",
    "// New script\n\nwait(1s)\nclick(50%, 50%)\n",
    'script_templates',
  ),
  'script_templates.autoClicker': Msg("Автокликер", "Auto clicker", 'script_templates'),
  'script_templates.clickAtEveryMs': Msg(
    "Клик в {arg0} каждые {arg1} мс.",
    "Click at {arg0} every {arg1} ms.",
    'script_templates',
  ),
  'script_templates.repeatForever': Msg(
    "repeat {          // без конца",
    "repeat {          // forever",
    'script_templates',
  ),
  'script_templates.repeatKeyLogPressedWait': Msg(
    "{arg0}\nrepeat {\n    key({arg1})\n    log(\"нажал\", {arg2})\n    wait(random({arg3}, {arg4}) * 1000)\n}\n",
    "{arg0}\nrepeat {\n    key({arg1})\n    log(\"pressed\", {arg2})\n    wait(random({arg3}, {arg4}) * 1000)\n}\n",
    'script_templates',
  ),
  'script_templates.pressAKey': Msg("Нажимать клавишу", "Press a key", 'script_templates'),
  'script_templates.pressEveryToSeconds': Msg(
    "Нажимает {arg0} раз в {arg1}–{arg2} с.",
    "Press {arg0} every {arg1} to {arg2} seconds.",
    'script_templates',
  ),
  'script_templates.changed': Msg("изменилась", "changed", 'script_templates'),
  'script_templates.useScreenWatchALog': Msg(
    "{arg0}\nuse_screen()\nwatch({arg1}, (a) => {\n    log(\"сработало, цвет области\", a.color)\n    click({arg2})          // что сделать — можно дописать здесь\n}, when: {arg3}, every: {arg4}{arg5})\n\nwhile (true) { wait(1s) }   // основной код ждёт, watch работает сам\n",
    "{arg0}\nuse_screen()\nwatch({arg1}, (a) => {\n    log(\"triggered, region color\", a.color)\n    click({arg2})          // add your actions here\n}, when: {arg3}, every: {arg4}{arg5})\n\nwhile (true) { wait(1s) }   // keep the watcher running\n",
    'script_templates',
  ),
  'script_templates.watchARegion': Msg("Следить за областью", "Watch a region", 'script_templates'),
  'script_templates.whenRegionMatchesClickAt': Msg(
    "Область {arg0}: когда «{arg1}» — клик в {arg2}.",
    "When region {arg0} matches \"{arg1}\", click at {arg2}.",
    'script_templates',
  ),
  'script_templates.button': Msg("кнопка", "button", 'script_templates'),
  'script_templates.ifClickImageTimeoutS': Msg(
    "{arg0}\nif (click_image({arg1}, timeout: {arg2}s)) {\n    log(\"нажал\", {arg3})\n} else {\n    log(\"так и не появилась:\", {arg4})\n}\n",
    "{arg0}\nif (click_image({arg1}, timeout: {arg2}s)) {\n    log(\"clicked\", {arg3})\n} else {\n    log(\"not found:\", {arg4})\n}\n",
    'script_templates',
  ),
  'script_templates.waitForAButtonAnd': Msg(
    "Дождаться кнопки и нажать",
    "Wait for a button and click",
    'script_templates',
  ),
  'script_templates.waitUpToSFor': Msg(
    "Ждёт «{arg0}» до {arg1} с и нажимает.",
    "Wait up to {arg1} s for \"{arg0}\", then click it.",
    'script_templates',
  ),
  'script_templates.repeatIfClickImageLog': Msg(
    "{arg0}\nrepeat {\n    if (click_image({arg1})) {\n        log(\"нажал\", {arg2})\n        wait(2s)          // дать окну закрыться\n    }\n    wait({arg3})\n}\n",
    "{arg0}\nrepeat {\n    if (click_image({arg1})) {\n        log(\"clicked\", {arg2})\n        wait(2s)          // let the window close\n    }\n    wait({arg3})\n}\n",
    'script_templates',
  ),
  'script_templates.clickAButtonWhenIt': Msg(
    "Нажимать кнопку, когда появится",
    "Click a button when it appears",
    'script_templates',
  ),
  'script_templates.watchForAndClickIt': Msg(
    "Следит за «{arg0}» и нажимает её.",
    "Watch for \"{arg0}\" and click it.",
    'script_templates',
  ),
  'script_templates.collect': Msg("собрать", "collect", 'script_templates'),
  'script_templates.repeatIfClickImageTimeout': Msg(
    "{arg0}\nrepeat {\n    if (click_image({arg1}, timeout: 10s)) {\n        log(\"награда собрана\")\n    } else {\n        log(\"награды пока нет\")\n    }\n    wait({arg2}m)\n}\n",
    "{arg0}\nrepeat {\n    if (click_image({arg1}, timeout: 10s)) {\n        log(\"reward collected\")\n    } else {\n        log(\"no reward yet\")\n    }\n    wait({arg2}m)\n}\n",
    'script_templates',
  ),
  'script_templates.collectAReward': Msg("Собирать награду", "Collect a reward", 'script_templates'),
  'script_templates.clickEveryMin': Msg(
    "Раз в {arg0} мин нажимает «{arg1}».",
    "Click \"{arg1}\" every {arg0} min.",
    'script_templates',
  ),
  'script_templates.item': Msg("предмет", "item", 'script_templates'),
  'script_templates.countWhileClickImageCount': Msg(
    "{arg0}\ncount = 0\nwhile (click_image({arg1})) {\n    count++\n    wait({arg2})\n}\nlog(\"картинка пропала, нажатий:\", count)\n",
    "{arg0}\ncount = 0\nwhile (click_image({arg1})) {\n    count++\n    wait({arg2})\n}\nlog(\"image gone, clicks:\", count)\n",
    'script_templates',
  ),
  'script_templates.clickWhileVisible': Msg(
    "Кликать, пока видна картинка",
    "Click while visible",
    'script_templates',
  ),
  'script_templates.clickWhileItIsOn': Msg(
    "Нажимает «{arg0}», пока она на экране.",
    "Click \"{arg0}\" while it is on screen.",
    'script_templates',
  ),
  'script_templates.ready': Msg("Готово", "Ready", 'script_templates'),
  'script_templates.ifWaitTextTimeoutM': Msg(
    "{arg0}\nif (wait_text({arg1}, {arg2}, timeout: {arg3}m)) {\n    click({arg4})\n    log(\"надпись появилась — нажал\")\n} else {\n    log(\"надпись так и не появилась\")\n}\n",
    "{arg0}\nif (wait_text({arg1}, {arg2}, timeout: {arg3}m)) {\n    click({arg4})\n    log(\"text appeared, clicked\")\n} else {\n    log(\"text did not appear\")\n}\n",
    'script_templates',
  ),
  'script_templates.waitForTextAndClick': Msg(
    "Дождаться надписи и нажать",
    "Wait for text and click",
    'script_templates',
  ),
  'script_templates.waitForAndClickAt': Msg(
    "Ждёт «{arg0}» и нажимает в {arg1}.",
    "Wait for \"{arg0}\" and click at {arg1}.",
    'script_templates',
  ),
  'script_templates.repeatIfWaitPixelTimeout': Msg(
    "{arg0}\nrepeat {\n    if (wait_pixel({arg1}, {arg2}, timeout: 1h)) {\n        key({arg3})\n        log(\"цвет появился — нажал\", {arg4})\n        // ждём, пока цвет уйдёт, чтобы не нажимать много раз подряд\n        while (pixel_is({arg5}, {arg6})) {\n            wait(200)\n        }\n    }\n}\n",
    "{arg0}\nrepeat {\n    if (wait_pixel({arg1}, {arg2}, timeout: 1h)) {\n        key({arg3})\n        log(\"color appeared, pressed\", {arg4})\n        // wait until the color changes before pressing again\n        while (pixel_is({arg5}, {arg6})) {\n            wait(200)\n        }\n    }\n}\n",
    'script_templates',
  ),
  'script_templates.waitForAColorAnd': Msg(
    "Ждать цвет и нажать клавишу",
    "Wait for a color and press a key",
    'script_templates',
  ),
  'script_templates.whenTurnsPress': Msg(
    "Когда {arg0} станет {arg1}, нажимает {arg2}.",
    "When {arg0} turns {arg1}, press {arg2}.",
    'script_templates',
  ),
  'script_templates.repeatNReadNumberIf': Msg(
    "{arg0}\nrepeat {\n    n = read_number({arg1})\n    if (n == null) {\n        log(\"число не прочиталось — проверьте область\")\n    } else if (n >= {arg2}) {\n        log(\"готово, набрано\", n)\n        break\n    } else {\n        click_image({arg3}, timeout: 30s)\n    }\n    wait(2s)\n}\n",
    "{arg0}\nrepeat {\n    n = read_number({arg1})\n    if (n == null) {\n        log(\"cannot read number, check the region\")\n    } else if (n >= {arg2}) {\n        log(\"done, total\", n)\n        break\n    } else {\n        click_image({arg3}, timeout: 30s)\n    }\n    wait(2s)\n}\n",
    'script_templates',
  ),
  'script_templates.repeatUntilTheNumberReaches': Msg(
    "Фармить, пока число меньше {arg0}",
    "Repeat until the number reaches {arg0}",
    'script_templates',
  ),
  'script_templates.readTheNumberIn': Msg(
    "Число читается в области {arg0}.",
    "Read the number in {arg0}.",
    'script_templates',
  ),
  'script_templates.repeatAddYourActionsHere': Msg(
    "{arg0}\nrepeat ({arg1}) {\n    // ↓ сюда — ваши действия\n    click(50%, 50%)\n    wait({arg2}s)\n}\nlog(\"готово\")\n",
    "{arg0}\nrepeat ({arg1}) {\n    // add your actions here\n    click(50%, 50%)\n    wait({arg2}s)\n}\nlog(\"done\")\n",
    'script_templates',
  ),
  'script_templates.repeatActions': Msg("Повторить действия", "Repeat actions", 'script_templates'),
  'script_templates.repeatTimes': Msg(
    "Повторяет действия {arg0} раз.",
    "Repeat {arg0} times.",
    'script_templates',
  ),
  'script_templates.taskJson': Msg("задание.json", "task.json", 'script_templates'),
  'script_templates.repeatWaitFileKeyReady': Msg(
    "{arg0}\nrepeat {\n    wait_file({arg1}, key: \"ready\", value: true)\n    let task = read_json({arg2})\n    if (task.time) { wait_until(task.time) }\n    with_window({arg3}) {\n        click({arg4})\n        paste(task.prompt)\n        wait(300)\n        key({arg5})\n    }\n    write_json({arg6}, \"ready\", false)\n    write_json({arg7}, \"sent\", date() + \" \" + time())\n    log(\"отправлено:\", task.prompt)\n}\n",
    "{arg0}\nrepeat {\n    wait_file({arg1}, key: \"ready\", value: true)\n    let task = read_json({arg2})\n    if (task.time) { wait_until(task.time) }\n    with_window({arg3}) {\n        click({arg4})\n        paste(task.prompt)\n        wait(300)\n        key({arg5})\n    }\n    write_json({arg6}, \"ready\", false)\n    write_json({arg7}, \"sent\", date() + \" \" + time())\n    log(\"sent:\", task.prompt)\n}\n",
    'script_templates',
  ),
  'script_templates.messageFromAFile': Msg("Сообщение из файла", "Message from a file", 'script_templates'),
  'script_templates.waitForATaskIn': Msg(
    "Ждёт задание в {arg0}, вставляет текст в {arg1} и отправляет.\nФайл: {\"prompt\": \"текст\", \"time\": \"05:00\", \"ready\": true}; time — необязательно.",
    "Wait for a task in {arg0}, paste into {arg1} and send.\nFile: {\"prompt\": \"text\", \"time\": \"05:00\", \"ready\": true}. Time is optional.",
    'script_templates',
  ),
  'script_templates.loadThisLibraryWithUse': Msg(
    "// Библиотека функций. В другом скрипте подключите её строкой:\n//     use(\"имя этого скрипта\")\n// и вызывайте функции как свои: attack(500, 400), heal()\n\nlet attacks = 0   // общая для функций этого скрипта, снаружи не видна\n\nfunction attack(x, y) {\n    click(x, y)\n    key({arg0})\n    attacks++\n}\n\nfunction heal() {\n    // пример: красная полоска здоровья у левого края — выпить зелье\n    if (pixel_is(5%, 95%, \"#B00000\", 40)) { key(\"q\") }\n}\n\nfunction attack_count() { return attacks }\n\n// --- проверка: при use(\"…\") этот код НЕ выполняется ---\nset_option(\"dry_run\", true)   // без настоящих кликов\nattack(500, 400)\nheal()\nlog(\"атак:\", attack_count())\n",
    "// Load this library with use(\"script name\")\n// Call attack(500, 400) or heal() from your script.\n\nlet attacks = 0   // local to the library\n\nfunction attack(x, y) {\n    click(x, y)\n    key({arg0})\n    attacks++\n}\n\nfunction heal() {\n    // Press Q when the health bar turns red.\n    if (pixel_is(5%, 95%, \"#B00000\", 40)) { key(\"q\") }\n}\n\nfunction attack_count() { return attacks }\n\n// Test code is skipped by use().\nset_option(\"dry_run\", true)\nattack(500, 400)\nheal()\nlog(\"attacks:\", attack_count())\n",
    'script_templates',
  ),
};
