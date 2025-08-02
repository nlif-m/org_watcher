import 'package:logger/logger.dart';

class Log {
  static Logger? _instance;
  static Logger get instance => _instance ??= Logger();
  static Logger get i => Log.instance;
}
