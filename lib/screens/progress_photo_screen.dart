import 'package:path_provider/path_provider.dart';
import '../utils/shared_import.dart';

class ProgressPhotoModel {
  String path;
  String date;

  ProgressPhotoModel({required this.path, required this.date});

  Map<String, dynamic> toJson() => {
        'path': path,
        'date': date,
      };

  factory ProgressPhotoModel.fromJson(Map<String, dynamic> json) {
    return ProgressPhotoModel(
      path: json['path'],
      date: json['date'],
    );
  }
}

class ProgressPhotoScreen extends StatefulWidget {
  static String tag = '/ProgressPhotoScreen';

  @override
  _ProgressPhotoScreenState createState() => _ProgressPhotoScreenState();
}

class _ProgressPhotoScreenState extends State<ProgressPhotoScreen> {
  List<ProgressPhotoModel> photos = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? photosJson = prefs.getString('progress_photos');
    if (photosJson != null) {
      List<dynamic> jsonList = jsonDecode(photosJson);
      setState(() {
        photos = jsonList.map((e) => ProgressPhotoModel.fromJson(e)).toList();
        // Sort by date descending
        photos.sort((a, b) => b.date.compareTo(a.date));
      });
    }
  }

  Future<void> _savePhotos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String photosJson = jsonEncode(photos.map((e) => e.toJson()).toList());
    await prefs.setString('progress_photos', photosJson);
  }

  Future<void> _addPhoto(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File localImage =
          await File(image.path).copy('${appDir.path}/$fileName');

      setState(() {
        photos.insert(
            0,
            ProgressPhotoModel(
              path: localImage.path,
              date: DateTime.now().toIso8601String(),
            ));
      });
      _savePhotos();

      // Upload to server
      uploadProgressPhoto(localImage, DateTime.now().toIso8601String())
          .then((value) {
        toast("Photo backed up to server");
      }).catchError((e) {
        toast("Backup failed: $e");
      });
    }
  }

  Future<void> _deletePhoto(int index) async {
    showConfirmDialogCustom(
      context,
      title: "Delete this photo?",
      positiveText: "Delete",
      negativeText: "Cancel",
      onAccept: (c) async {
        File(photos[index].path).delete().ignore(); // Delete actual file
        setState(() {
          photos.removeAt(index);
        });
        _savePhotos();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget("Progress Photos", context: context),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (context) {
              return Wrap(
                children: [
                  ListTile(
                    leading: Icon(Icons.camera_alt),
                    title: Text('Take Photo'),
                    onTap: () {
                      finish(context);
                      _addPhoto(ImageSource.camera);
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.photo_library),
                    title: Text('Choose from Gallery'),
                    onTap: () {
                      finish(context);
                      _addPhoto(ImageSource.gallery);
                    },
                  ),
                ],
              );
            },
          );
        },
        child: Icon(Icons.add, color: Colors.white),
        backgroundColor: primaryColor,
      ),
      body: photos.isEmpty
          ? NoDataScreen(mTitle: "No progress photos yet").center()
          : GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onLongPress: () => _deletePhoto(index),
                  onTap: () {
                    // Open full screen view
                    Scaffold(
                      appBar: AppBar(
                          backgroundColor: Colors.black,
                          iconTheme: IconThemeData(color: Colors.white)),
                      body: PhotoView(
                        imageProvider: FileImage(File(photos[index].path)),
                      ),
                    ).launch(context);
                  },
                  child: Container(
                    decoration: boxDecorationWithRoundedCorners(
                      borderRadius: radius(12),
                      backgroundColor:
                          appStore.isDarkMode ? cardDarkColor : whiteColor,
                      border:
                          Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.file(
                              File(photos[index].path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                            DateFormat('MMM dd, yyyy')
                                .format(DateTime.parse(photos[index].date)),
                            style: secondaryTextStyle(size: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
