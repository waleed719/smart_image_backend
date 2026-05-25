import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final String url = 'http://127.0.0.1:9000';
  List<String> images = [];
  String? errorMessage;

  @override
  initState() {
    super.initState();
    loadImages();
  }

  void loadImages() async {
    try {
      final response = await http.get(Uri.parse('$url/all-images'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> imagesData = data['images'];

        setState(() {
          images = imagesData.map((img) => img['url'] as String).toList();
          errorMessage = null;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load images: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Backend unreachable: $e';
      });
    }
  }

  void uploadImage() async {
    ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$url/upload-image'),
      );
      request.files.add(
        http.MultipartFile.fromBytes('image', bytes, filename: image.name),
      );

      final response = await request.send();

      if (response.statusCode == 200) {
        print('Image uploaded successfully');
        loadImages();
      } else {
        print('Failed to upload image');
      }
    } else {
      print('No image selected');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: uploadImage,
        tooltip: 'Upload Image',
        child: const Icon(Icons.upload),
      ),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: images.isEmpty
          ? Center(
              child: errorMessage == null
                  ? CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(errorMessage!, textAlign: TextAlign.center),
                    ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                int columns = 2;

                if (constraints.maxWidth > 600) {
                  columns = 3;
                }

                if (constraints.maxWidth > 900) {
                  columns = 4;
                }

                return MasonryGridView.builder(
                  padding: const EdgeInsets.all(4),
                  gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                  ),
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(images[index], fit: BoxFit.cover),
                    );
                  },
                );
              },
            ),
    );
  }
}
