// Interface messages for onnx.
import 'catalog.dart';

const onnxMessages = <String, Msg>{
  'ort.cannotLoad': Msg("не удалось загрузить {arg0}: {arg1}", "cannot load {arg0}: {arg1}", 'ort'),
  'ort.onnxRuntimeIsMissingOrtgetapibase': Msg(
    "ONNX Runtime: нет OrtGetApiBase",
    "ONNX Runtime is missing OrtGetApiBase",
    'ort',
  ),
  'ort.outdatedOnnxRuntimeIn': Msg(
    "ONNX Runtime в {arg0} слишком старый",
    "Outdated ONNX Runtime in {arg0}",
    'ort',
  ),
};
