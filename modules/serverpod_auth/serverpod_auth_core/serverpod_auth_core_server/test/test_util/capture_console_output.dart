import 'dart:convert';
import 'dart:io';

/// Runs [body] with `stdout` and `stderr` redirected and returns everything
/// written to either of them.
Future<String> captureConsoleOutput(Future<void> Function() body) async {
  final console = _CapturingStdout();
  await IOOverrides.runZoned(
    body,
    stdout: () => console,
    stderr: () => console,
  );
  return console.output;
}

class _CapturingStdout implements Stdout {
  final _buffer = StringBuffer();

  String get output => _buffer.toString();

  @override
  Encoding encoding = utf8;

  @override
  String lineTerminator = '\n';

  @override
  void add(List<int> data) => _buffer.write(utf8.decode(data));

  @override
  void write(Object? object) => _buffer.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String sep = '']) =>
      _buffer.writeAll(objects, sep);

  @override
  void writeCharCode(int charCode) => _buffer.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);

  @override
  bool get hasTerminal => false;

  @override
  bool get supportsAnsiEscapes => false;

  @override
  Future<void> flush() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
