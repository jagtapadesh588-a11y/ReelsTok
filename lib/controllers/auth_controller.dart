import 'dart:io';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reels/constants.dart';
import 'package:reels/models/user.dart' as model;
import 'package:reels/views/screens/auth/login_screen.dart';
import 'package:reels/views/screens/home_screen.dart';

class AuthController extends GetxController {
  static AuthController instance = Get.find();
  late Rx<User?> _user;

  @override
  void onReady() {
    super.onReady();
    _user = Rx<User?>(firebaseAuth.currentUser);
    _user.bindStream(firebaseAuth.authStateChanges());
    ever(_user, _setInitialScreen);
  }

  _setInitialScreen(User? user){
    if(user == null){
      Get.offAll(()=> LoginScreen());
    }else
      {
        Get.offAll(()=>const HomeScreen());
      }
  }

  // ✅ Make picked image observable
  final Rx<File?> _pickedImage = Rx<File?>(null);
  File? get profilePhoto => _pickedImage.value;
  User get user => _user.value!;

  // ✅ Pick Image
  Future<void> pickImage() async {
    final pickedImage =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      _pickedImage.value = File(pickedImage.path);
      Get.snackbar(
        'Profile Picture',
        'You have successfully selected your profile picture!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'No Image Selected',
        'Please pick an image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ✅ Upload to Firebase Storage
  Future<String> _uploadToStorage(File image) async {
    try {
      Reference ref = firebaseStorage
          .ref()
          .child('profilePics')
          .child(firebaseAuth.currentUser!.uid);
      UploadTask uploadTask = ref.putFile(image);
      TaskSnapshot snap = await uploadTask;
      String downloadUrl = await snap.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ Registering the user
  Future<void> registerUser(
      String username, String email, String password, File? image) async {
    try {
      if (username.isNotEmpty &&
          email.isNotEmpty &&
          password.isNotEmpty &&
          image != null) {
        // ✅ Create user in FirebaseAuth
        UserCredential cred = await firebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // ✅ Upload profile picture
        String downloadUrl = await _uploadToStorage(image);

        // ✅ Create user model
        model.User user = model.User(
          name: username,
          email: email,
          uid: cred.user!.uid,
          profilePhoto: downloadUrl,
        );

        // ✅ Save user in Firestore
        await firestore
            .collection('users')
            .doc(cred.user!.uid)
            .set(user.toJson());

        // ✅ Show success snackbar
        Get.snackbar(
          "Account Created",
          "Welcome $username!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: const Color(0xFFFFFFFF),
        );
      } else {
        Get.snackbar(
          "Error Creating Account",
          'Please fill all fields and select a profile picture',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error Creating Account",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: const Color(0xFFFFFFFF),
      );
    }
  }
  void loginUser(String email, String password) async{
    try{
      if(email.isNotEmpty &&
      password.isNotEmpty){
      await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      }else{
        Get.snackbar('Error Login ', 'Please Enter All The Fields');
      }
    }catch(e){
      Get.snackbar('Error Logging', e.toString());
    }
  }

  signOut() async{
    await firebaseAuth.signOut();
  }

}
