// Texts for the average colour of a captured region on the Pictures page.

import 'catalog.dart';

const visionStrings = <String, Msg>{
  'vision.averageColor': Msg('Средний цвет снимка', 'Average colour of the capture',
      'раздел «Картинки»: подпись рядом с образцом цвета выделенной области'),
  'vision.copyColor': Msg('Скопировать цвет', 'Copy colour',
      'раздел «Картинки»: кнопка копирования значения #RRGGBB'),
  'vision.colorCopied': Msg('Цвет скопирован', 'Colour copied',
      'уведомление после копирования среднего цвета снимка'),
  'vision.averageColorCommand': Msg(
      'Средний цвет этой области на экране в момент запуска команды',
      'Average colour of this region on screen when the command runs',
      'подсказка к готовой команде avg_color в разделе «Картинки»'),
};
