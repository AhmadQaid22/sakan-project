import 'package:flutter/material.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});
  @override
  State<CreateAccountPage> createState() => CreateAccountPageState();
}
class CreateAccountPageState extends State<CreateAccountPage> {
  @override
   Widget build(BuildContext context) {
     return MaterialApp(
      debugShowCheckedModeBanner:false,
      home: Scaffold(
        appBar: AppBar(backgroundColor: Colors.white),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              // mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Create an Account",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 40,
                    color: Colors.black,
                  ),
                ),
                Text(
                  "Enter the information below to get started",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                SizedBox(height: 8),
                Card(
                  elevation: 8,
                  margin: EdgeInsets.all(12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      label: Text("FirstName", style: TextStyle(fontSize: 16)),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF4E45DC),
                          width: 2,
                        ),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ),
                Card(
                  elevation: 8,
                  margin: EdgeInsets.all(12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      label: Text("LastName", style: TextStyle(fontSize: 16)),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF4E45DC),
                          width: 2,
                        ),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ),
                Card(
                  elevation: 8,
                  margin: EdgeInsets.all(12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      label: Text(
                        "PhoneNumber",
                        style: TextStyle(fontSize: 14),
                      ),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF4E45DC),
                          width: 2,
                        ),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ),
                Card(
                  elevation: 8,
                  margin: EdgeInsets.all(12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      label: Text("Password", style: TextStyle(fontSize: 17)),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF4E45DC),
                          width: 2,
                        ),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ),
                Card(
                  elevation: 8,
                  margin: EdgeInsets.all(12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      label: Text(
                        "Confirm password",
                        style: TextStyle(fontSize: 15),
                      ),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF4E45DC),
                          width: 2,
                        ),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ),
                   Card(
                        elevation: 8,
                        margin: EdgeInsets.all(12),
                        child: TextFormField(
                          decoration: InputDecoration(
                          label: Text("Role",style: TextStyle(fontSize: 18),),
                            border: OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF4E45DC),width: 2)
                          ),
                          fillColor: Colors.white,
                          filled: true),
                        ),
                      ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Switch(
                        activeColor: Color(0xFF4E45DC),
                        inactiveThumbColor: Colors.grey,
                        value: true,
                        onChanged: (val) {},
                      ),
                      Text(
                        " I agree to the Terms of service and privacy policy",
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4E45DC),
                            minimumSize: Size(50, 50),
                            foregroundColor: Colors.white,
                          ),
                          child: Text("Sign up"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}}
 