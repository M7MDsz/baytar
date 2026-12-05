import 'package:image_picker/image_picker.dart' show XFile;

import '../../core/storage.dart';
import '../../core/supabase.dart';
import 'animal.dart';

class AnimalsRepository {
  static const _bucket = 'animal-photos';

  Future<List<Animal>> mine() async {
    final rows = await db.from('animals').select().eq('owner_id', currentUserId!).order('created_at');
    return rows.map(Animal.fromMap).toList();
  }

  Future<Animal> byId(String id) async =>
      Animal.fromMap(await db.from('animals').select().eq('id', id).single());

  /// Creates the animal when [id] is null, otherwise updates it. Uploads [photo] first when given.
  Future<Animal> save({String? id, required Map<String, dynamic> fields, XFile? photo}) async {
    final values = {...fields};
    if (photo != null) {
      // The name, not the path: in a browser the path is a blob: URL with no extension.
      final ext = extensionOf(photo.name);
      values['photo_path'] = await uploadXFile(
        _bucket,
        userFilePath('animals', ext),
        photo,
        contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
      );
    }
    final query = id == null
        ? db.from('animals').insert(values)
        : db.from('animals').update(values).eq('id', id);
    return Animal.fromMap(await query.select().single());
  }

  Future<String> photoUrl(String path) => signedUrl(_bucket, path);
}
