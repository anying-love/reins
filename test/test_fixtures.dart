import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

/// A tiny valid PNG used as the image attachment in the tests.
const String _fixtureBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAFklEQVR4nGP8z8Dwn4EIwESMolFFlAEAiTkDEbUyortAAAAAElFTkSuQmCA=';

/// Returns the image fixture used by the tests, creating it when missing.
///
/// The fixture is restored on demand because the database tests delete the
/// images they attach to a message, which can remove the fixture itself.
/// Every test file uses its own file name so that files running in parallel
/// do not interfere with each other.
File ensureImageFixture({String name = 'test_image.png'}) {
  final directory = path.join(Directory.current.path, 'test', 'assets', 'images');
  final file = File(path.join(directory, name));

  if (!file.existsSync()) {
    Directory(directory).createSync(recursive: true);
    file.writeAsBytesSync(base64Decode(_fixtureBase64));
  }

  return file;
}
