import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firestore İşlemleri',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: Iskele(),
    );
  }
}

class Iskele extends StatefulWidget {
  @override
  _IskeleState createState() => _IskeleState();
}

class _IskeleState extends State<Iskele> {
  TextEditingController t1 = TextEditingController(); 
  TextEditingController t2 = TextEditingController(); 

  var gelenYaziBasligi = "";
  var gelenYaziIcerigi = "";

  // Yardımcı Fonksiyon: Kullanıcıya mesaj göstermek için
  void mesajGoster(String mesaj, Color renk) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        backgroundColor: renk,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // --- VERİ EKLEME ---
  void yaziEkle() {
    if (t1.text.isEmpty) {
      mesajGoster("Lütfen bir başlık giriniz!", Colors.red);
      return;
    }

    FirebaseFirestore.instance
        .collection("yazilar")
        .doc(t1.text)
        .set({'baslik': t1.text, 'icerik': t2.text})
        .then((_) {
      mesajGoster("Yazı başarıyla eklendi.", Colors.green);
      t1.clear(); 
      t2.clear();
    }).catchError((error) {
      mesajGoster("Hata oluştu: $error", Colors.red);
    });
  }

  // --- VERİ GÜNCELLEME ---
  void yaziGuncelle() {
    if (t1.text.isEmpty) return;

    FirebaseFirestore.instance
        .collection("yazilar")
        .doc(t1.text)
        .update({'baslik': t1.text, 'icerik': t2.text})
        .then((_) {
      mesajGoster("Yazı güncellendi.", const Color.fromARGB(255, 0, 191, 255));
    }).catchError((error) {
      mesajGoster("Hata: Bu başlıkta bir kayıt bulunamadı!", Colors.redAccent);
    });
  }

  // --- VERİ SİLME ---
  void yaziSil() {
    if (t1.text.isEmpty) return;

    FirebaseFirestore.instance
        .collection("yazilar")
        .doc(t1.text)
        .delete()
        .then((_) {
      mesajGoster("Yazı silindi.", Colors.red);
      t1.clear();
      t2.clear();
    });
  }

  // --- VERİ GETİRME ---
  void yaziGetir() {
    if (t1.text.isEmpty) {
      mesajGoster("Lütfen getirmek istediğiniz başlığı girin!", Colors.red);
      return;
    }

    FirebaseFirestore.instance
        .collection("yazilar")
        .doc(t1.text)
        .get()
        .then((gelenVeri) {
      if (gelenVeri.exists) {
        setState(() {
          //Gelen veriyi değişkenlere ata
          gelenYaziBasligi = gelenVeri.data()!['baslik'];
          gelenYaziIcerigi = gelenVeri.data()!['icerik'];
        });
        mesajGoster("Veri başarıyla getirildi.", Colors.blue);
      } else {
        mesajGoster("Bu başlıkta bir veri bulunamadı.", Colors.redAccent);
      }
    }).catchError((error) {
      mesajGoster("Hata: $error", Colors.red);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Firestore Panel", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6A11CB), 
              Color(0xFF2575FC), 
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextField(
                    controller: t1,
                    decoration: InputDecoration(
                      hintText: "Başlık (ID)",
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      prefixIcon: Icon(Icons.title, color: Colors.deepPurple),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // İçerik Alanı
                  TextField(
                    controller: t2,
                    decoration: InputDecoration(
                      hintText: "İçerik",
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      prefixIcon: Icon(Icons.description, color: Colors.deepPurple),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  
                  // --- BUTONLAR ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: yaziEkle,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: Text("Ekle"),
                      ),
                      ElevatedButton(
                        onPressed: yaziGuncelle,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        child: Text("Güncelle"),
                      ),
                      ElevatedButton(
                        onPressed: yaziSil,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                        child: Text("Sil"),
                      ),
                      ElevatedButton(
                        onPressed: yaziGetir,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: Text("Getir"),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 30),

                  // Veri getirildiğinde burada gözükecek
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.article, color: Colors.deepPurple, size: 50),
                      title: Text(
                        gelenYaziBasligi.isEmpty ? "Henüz Başlık Yok" : gelenYaziBasligi,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        gelenYaziIcerigi.isEmpty ? "Henüz İçerik Yok" : gelenYaziIcerigi,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}