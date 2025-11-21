import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Eğer flutterfire configure yaptıysanız bu satırın yorumunu kaldırın:
// import 'firebase_options.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase Başlatma
  // Web için options parametresi zorunludur.
  // Eğer firebase_options.dart dosyanız varsa:
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Eğer yoksa (ve sadece test yapıyorsanız) burası varsayılan olarak kalabilir
  // ama Web'de hata alırsanız options eklemeniz gerekir.
  await Firebase.initializeApp(); 

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Blog Uygulaması',
      home: Iskele(),
    );
  }
}

class Iskele extends StatefulWidget {
  @override
  _IskeleState createState() => _IskeleState();
}

class _IskeleState extends State<Iskele> {
  // 1. Firestore Referansı
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  TextEditingController t1 = TextEditingController();
  TextEditingController t2 = TextEditingController();

  // Güncelleme ve Silme işlemi için seçilen dökümanın ID'sini tutar
  String? secilenId;

  // EKLEME FONKSİYONU
  void ekle() async {
    Map<String, dynamic> eklenecekVeri = {
      'baslik': t1.text,
      'icerik': t2.text,
      'tarih': FieldValue.serverTimestamp(), // Sıralama için tarih ekledik
    };

    await _firestore.collection("Yazilar").add(eklenecekVeri);
    
    t1.clear();
    t2.clear();
    print("Veri Eklendi");
  }

  // GÜNCELLEME FONKSİYONU
  void guncelle() async {
    if (secilenId == null) {
      print("Lütfen listeden güncellenecek bir öğe seçin!");
      return;
    }

    await _firestore.collection("Yazilar").doc(secilenId).update({
      'baslik': t1.text,
      'icerik': t2.text,
    });

    t1.clear();
    t2.clear();
    setState(() {
      secilenId = null; // Seçimi sıfırla
    });
    print("Veri Güncellendi");
  }

  // SİLME FONKSİYONU
  void sil() async {
    if (secilenId == null) {
      print("Lütfen listeden silinecek bir öğe seçin!");
      return;
    }

    await _firestore.collection("Yazilar").doc(secilenId).delete();

    t1.clear();
    t2.clear();
    setState(() {
      secilenId = null; // Seçimi sıfırla
    });
    print("Veri Silindi");
  }

  // GÖSTER FONKSİYONU (Konsola yazar)
  void goster() async {
    var veriler = await _firestore.collection("Yazilar").get();
    for (var doc in veriler.docs) {
      print(doc.data());
    }
    print("Veriler konsola yazdırıldı.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Blog Uygulaması"),
      ),
      body: Container(
        margin: EdgeInsets.all(20.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: t1,
              decoration: InputDecoration(hintText: "Başlık"),
            ),
            TextField(
              controller: t2,
              decoration: InputDecoration(hintText: "İçerik"),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                ElevatedButton(onPressed: ekle, child: Text("Ekle")),
                ElevatedButton(onPressed: guncelle, child: Text("Güncelle")),
                ElevatedButton(onPressed: sil, child: Text("Sil")),
                ElevatedButton(onPressed: goster, child: Text("Konsol")),
              ],
            ),
            SizedBox(height: 20),
            Divider(),
            // VERİLERİ CANLI LİSTELEMEK İÇİN STREAMBUILDER
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('Yazilar').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var myDoc = snapshot.data!.docs[index];
                      
                      return Card(
                        child: ListTile(
                          title: Text(myDoc['baslik']),
                          subtitle: Text(myDoc['icerik']),
                          // Listeye tıklanınca verileri yukarı taşıyoruz
                          onTap: () {
                            t1.text = myDoc['baslik'];
                            t2.text = myDoc['icerik'];
                            setState(() {
                              secilenId = myDoc.id; // ID'yi kaydettik
                            });
                            print("Seçilen ID: $secilenId");
                          },
                          trailing: secilenId == myDoc.id 
                              ? Icon(Icons.check_circle, color: Colors.green) 
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}