import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:campus_lost/core/config/app_environment.dart';

FirebaseStorage campusStorage() {
  final app = Firebase.app();
  if (app.options.projectId == AppEnvironment.developmentProjectId) {
    return FirebaseStorage.instanceFor(
      app: app,
      bucket: 'gs://demo-campuslost.appspot.com',
    );
  }
  return FirebaseStorage.instanceFor(app: app);
}
