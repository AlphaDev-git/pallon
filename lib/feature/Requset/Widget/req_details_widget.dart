import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pallon_lastversion/feature/Requset/Widget/req_data_table_details.dart';
import 'package:pallon_lastversion/Core/Services/app_notifier.dart';
import '../../../Core/Widgets/image_view.dart';
import '../../../models/req_data_model.dart';
import '../../../models/user_model.dart';
import '../../MainScreen/function/main_function.dart';
import '../functions/req_functions.dart';
import 'package:pallon_lastversion/Core/Utils/nav_utils.dart';
import '../../Orders/function/order_function.dart';


class ReqDetailsWidget extends StatefulWidget{
  ReqDataModel req;
  ReqDetailsWidget(this.req);
  @override
  State<StatefulWidget> createState() {
    return _ReqDetailsWidget();
  }

}


class _ReqDetailsWidget extends State<ReqDetailsWidget>{
  final FirebaseAuth _auth=FirebaseAuth.instance;
  UserModel userModel=UserModel(doc: "doc", email: "email", phone: "phone", name: "name", pic: "pic", type: "type");
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;
  TextEditingController name=TextEditingController();
  TextEditingController total_price=TextEditingController();
  TextEditingController fees_price=TextEditingController();
  TextEditingController dep_price=TextEditingController();
  TextEditingController phone=TextEditingController();
  TextEditingController type=TextEditingController();
  TextEditingController nameofevent=TextEditingController();
  TextEditingController address=TextEditingController();
  TextEditingController typeofbuilding=TextEditingController();
  TextEditingController float=TextEditingController();
  TextEditingController hour=TextEditingController();
  TextEditingController date=TextEditingController();
  TextEditingController _banktype=TextEditingController();
  TextEditingController _branch=TextEditingController();
  bool _creatingJobOrder = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    GetAllReqData();
    GetUserType();
  }
  void GetUserType()async{
    userModel =(await GetUserData(_auth.currentUser!.uid))!;
    setState(() {
      userModel;
    });
  }
  void GetAllReqData()async{
    widget.req=await GetReqDesign(widget.req,context);
    setState(() {
      widget.req;
    });
    widget.req=await GetReqItem(widget.req,context);
    setState(() {
      widget.req;
       name=TextEditingController(
         text: widget.req.name
       );
       phone=TextEditingController(
         text: widget.req.phone
       );
       type=TextEditingController(
         text: widget.req.typeOfEvent
       );
       nameofevent=TextEditingController(
         text: widget.req.ownerOfevent
       );
       address=TextEditingController(
         text: widget.req.address
       );
       typeofbuilding=TextEditingController(
         text: widget.req.typeOfBuilding
       );
       float=TextEditingController(
         text: widget.req.float
       );
       hour=TextEditingController(
         text: widget.req.hour
       );
       date=TextEditingController(
         text: widget.req.date
       );
      total_price=TextEditingController(text: widget.req.total);
      fees_price=TextEditingController(text: widget.req.fees);
      dep_price=TextEditingController(text: widget.req.deposite);
      _banktype=TextEditingController(text: widget.req.typebank);
      _branch=TextEditingController(text: widget.req.branch);
    });
  }

  double? _parseNonNegative(String raw) {
    final value = double.tryParse(raw.trim());
    if (value == null) return null;
    if (value.isNaN || value.isInfinite) return null;
    if (value < 0) return null;
    return value;
  }

  Future<void> _handleJobOrderPressed() async {
    if (_creatingJobOrder) return;

    final branch = _branch.text.trim();
    final bankType = _banktype.text.trim();
    final depositText = dep_price.text.trim();
    final feesText = fees_price.text.trim();
    final totalText = total_price.text.trim();

    final missing = <String>[];
    if (branch.isEmpty) missing.add("Branch".tr);
    if (bankType.isEmpty) missing.add("BankType".tr);
    if (depositText.isEmpty) missing.add("Deposit".tr);
    if (feesText.isEmpty) missing.add("Fees".tr);
    if (totalText.isEmpty) missing.add("Total".tr);

    if (missing.isNotEmpty) {
      AppNotifier.instance.warning(
        "${"Please fill required fields".tr}: ${missing.join(", ")}",
      );
      return;
    }

    if (_parseNonNegative(depositText) == null ||
        _parseNonNegative(feesText) == null ||
        _parseNonNegative(totalText) == null) {
      AppNotifier.instance.warning("Please enter valid numbers".tr);
      return;
    }

    final reqId = widget.req.doc.trim();
    if (reqId.isEmpty) {
      AppNotifier.instance.error("لا يوجد رقم طلب صالح".tr);
      return;
    }

    setState(() => _creatingJobOrder = true);
    debugPrint('JobOrderButton: pressed for req=$reqId');
    debugPrint('JobOrderButton: payload branch=$branch bankType=$bankType '
        'deposit=$depositText fees=$feesText total=$totalText');

    try {
      final jobNo = await createJobOrderFromRequest(context, reqId);
      if (!mounted) return;
      if (jobNo == null) {
        AppNotifier.instance.error("job_order_create_failed".tr);
        return;
      }

      setState(() {
        widget.req.status = 'order';
        widget.req.jobOrderNumber = jobNo;
      });

      AppNotifier.instance.success("job_order_created".tr);
      debugPrint('JobOrderButton: success jobOrderNumber=$jobNo');

      Get.toNamed(
        '/order-details',
        arguments: {'orderId': reqId},
      );
    } catch (e) {
      debugPrint('JobOrderButton: failed: $e');
      if (!mounted) return;
      AppNotifier.instance.error("job_order_create_failed".tr);
    } finally {
      if (mounted) {
        setState(() => _creatingJobOrder = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery
        .of(context)
        .size
        .height;
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    double imagePreviewWidth = screenWidth * 0.4;
    double imagePreviewMargin = screenWidth * 0.02;
    double imagePreviewBorderRadius = screenWidth * 0.02;
    double imagePickerHeight = screenHeight * 0.2;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: screenHeight * 0.25,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF07933E),
                    Color(0xFF007530),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
              padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.08,
                  vertical: screenHeight * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.04),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Request Details'.tr,
                            style: TextStyle(
                              fontSize: screenWidth * 0.085,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.005),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Name'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    controller: name,
                    obscureText: false,
                    enabled: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.name,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Phone Number'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: phone,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Type Of Event'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: type,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.text,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Owner Of Event'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: nameofevent,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.name,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Hour'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: hour,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Date'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: date,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.datetime,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Address'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: address,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.streetAddress,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'type of building'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: typeofbuilding,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.text,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Float'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: float,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text("Items".tr,style: TextStyle(
                    fontSize: screenWidth*0.07,
                    fontWeight: FontWeight.bold
                  ),),
                  ReqDataTableDetails(widget.req,context),
                  SizedBox(height: screenHeight * 0.04),
                  widget.req.des.isEmpty?Text("No Special Desgin".tr)
                      :Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Special Desgin".tr,style: TextStyle(
                              fontSize: screenWidth*0.07,
                              fontWeight: FontWeight.bold
                          )),
                          GestureDetector(
                                              child: SizedBox(
                          height: imagePickerHeight,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.req.des.length,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: (){
                                  Get.to(() => ViewImage(widget.req.des[index]),duration: Duration(seconds: 1),transition: Transition.zoom);
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      width: imagePreviewWidth,
                                      margin: EdgeInsets.all(imagePreviewMargin),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                        BorderRadius.circular(imagePreviewBorderRadius),
                                        image: DecorationImage(
                                          image: NetworkImage(widget.req.des[index]),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                                              ),
                                            ),
                        ],
                      ),
                  Divider(
                    thickness: 1,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Notes".tr,style: TextStyle(
                          fontSize: screenWidth*0.07,
                          fontWeight: FontWeight.bold
                      )),
                      Text(
                        "${widget.req.notes}",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: screenWidth*0.06
                        ),
                      ),

                    ],
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Branch'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: _branch,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),

                  Text(
                    'BankType'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: _banktype,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Deposit'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: dep_price,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Fees'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: fees_price,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Total'.tr,
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextFormField(
                    enabled: false,
                    controller: total_price,
                    obscureText: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                 if (userModel.type != "client") ...[
                   if (widget.req.status == "active")
                     Padding(
                   padding: const EdgeInsets.all(18.0),
                   child: SizedBox(
                     width: double.infinity,
                     height: screenHeight * 0.07,
                     child: ElevatedButton(
                       onPressed: _creatingJobOrder ? null : _handleJobOrderPressed,
                       style: ElevatedButton.styleFrom(
                         backgroundColor: const Color(0xFF07933E),
                         shape: RoundedRectangleBorder(
                           borderRadius:
                           BorderRadius.circular(screenWidth * 0.05),
                         ),
                         elevation: 5,
                       ),
                       child: _creatingJobOrder
                           ? const SizedBox(
                               width: 22,
                               height: 22,
                               child: CircularProgressIndicator(
                                 strokeWidth: 2.4,
                                 color: Colors.white,
                               ),
                             )
                           : Text(
                               "Jop Order".tr,
                               style: TextStyle(
                                   fontSize: screenWidth * 0.05,
                                   fontWeight: FontWeight.bold,
                                   color: Colors.white),
                             ),
                     ),
                   ),
                   )
                   else if (widget.req.status == "inreview")
                     Column(
                       children: [
                         Padding(
                           padding: const EdgeInsets.all(18.0),
                           child: SizedBox(
                             width: double.infinity,
                             height: screenHeight * 0.07,
                             child: ElevatedButton(
                               onPressed: ()async {
                                 await _firestore.collection('req').doc(widget.req.doc).update({
                                   'status':'active',
                                 }).whenComplete((){safeBack();});

                               },
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: const Color(0xFF07933E),
                                 shape: RoundedRectangleBorder(
                                   borderRadius:
                                   BorderRadius.circular(screenWidth * 0.05),
                                 ),
                                 elevation: 5,
                               ),
                               child: Text(
                                 "Accept".tr,
                                 style: TextStyle(
                                     fontSize: screenWidth * 0.05,
                                     fontWeight: FontWeight.bold,
                                     color: Colors.white),
                               ),
                             ),
                           ),
                         ),
                         Padding(
                           padding: const EdgeInsets.all(18.0),
                           child: SizedBox(
                             width: double.infinity,
                             height: screenHeight * 0.07,
                             child: ElevatedButton(
                               onPressed: ()async {
                                 await _firestore.collection('req').doc(widget.req.doc).delete();
                                 safeBack();
                               },
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: const Color(0xFFCE232B),
                                 shape: RoundedRectangleBorder(
                                   borderRadius:
                                   BorderRadius.circular(screenWidth * 0.05),
                                 ),
                                 elevation: 5,
                               ),
                               child: Text(
                                 "Reject".tr,
                                 style: TextStyle(
                                     fontSize: screenWidth * 0.05,
                                     fontWeight: FontWeight.bold,
                                     color: Colors.white),
                               ),
                             ),
                           ),
                         ),
                       ],
                     )
                   else
                     Padding(
                       padding: const EdgeInsets.all(18.0),
                       child: SizedBox(
                         width: double.infinity,
                         height: screenHeight * 0.07,
                         child: ElevatedButton(
                           onPressed: null,
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Colors.grey,
                             shape: RoundedRectangleBorder(
                               borderRadius:
                               BorderRadius.circular(screenWidth * 0.05),
                             ),
                             elevation: 0,
                           ),
                           child: Text(
                             "created".tr,
                             style: TextStyle(
                                 fontSize: screenWidth * 0.05,
                                 fontWeight: FontWeight.bold,
                                 color: Colors.white),
                           ),
                         ),
                       ),
                     ),
                 ],
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

}
