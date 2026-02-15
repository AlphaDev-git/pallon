import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Core/Widgets/common_widgets.dart';
import '../../../models/user_model.dart';
import 'package:pallon_lastversion/Core/Utils/nav_utils.dart';

final FirebaseAuth _auth = FirebaseAuth.instance;
final FirebaseFirestore _firestore = FirebaseFirestore.instance;

Future<List<UserModel>> GetAllStaff() async {
  List<UserModel> users = [];
  try {
    await _firestore
        .collection('user')
        .where('type', isNotEqualTo: 'client')
        .get()
        .then((value) {
      print("size=${value.size}");
      for (int i = 0; i < value.size; i++) {
        if (value.docs[i].id == _auth.currentUser!.uid) {
        } else {
          UserModel user = UserModel(
            doc: value.docs[i].id,
            email: value.docs[i].get('email').toString(),
            phone: value.docs[i].get('phone').toString(),
            name: value.docs[i].get('name').toString(),
            pic: value.docs[i].get('pic').toString(),
            type: value.docs[i].get('type').toString(),
          );
          user.token = value.docs[i].get('token');
          users.add(user);
        }
      }
    });
    return users;
  } catch (e) {
    print(e);
    return users;
  }
}

Future<List<UserModel>> GetAllClients() async {
  List<UserModel> users = [];
  try {
    await _firestore
        .collection('user')
        .where('type', isEqualTo: 'client')
        .get()
        .then((value) {
      for (int i = 0; i < value.size; i++) {
        users.add(
          UserModel(
            doc: value.docs[i].id,
            email: value.docs[i].get('email'),
            phone: value.docs[i].get('phone'),
            name: value.docs[i].get('name'),
            pic: value.docs[i].get('pic'),
            type: value.docs[i].get('type'),
          ),
        );
      }
    });
    return users;
  } catch (e) {
    print(e);
    return users;
  }
}

Future<bool> UpdateStaffType(
    String docs, String type, BuildContext context) async {
  try {
    await _firestore.collection('user').doc(docs).update({
      'type': type,
    });
    return true;
  } catch (e) {
    print(e);
    ErrorCustom(context, e.toString());
    return false;
  }
}

void DeleteStaff(String docs, BuildContext context) async {
  try {
    await _firestore.collection('user').doc(docs).update({
      'type': "client",
    }).whenComplete(() {
      safeBack();
      mesgCustom(context, "تم حذف الموظف");
    });
  } catch (e) {
    ErrorCustom(context, e.toString());
  }
}
