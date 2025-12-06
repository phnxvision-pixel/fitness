import 'package:chat_gpt_sdk/chat_gpt_sdk.dart';
import '../utils/shared_import.dart';

class FoodAnalysisScreen extends StatefulWidget {
  static String tag = '/FoodAnalysisScreen';

  @override
  _FoodAnalysisScreenState createState() => _FoodAnalysisScreenState();
}

class _FoodAnalysisScreenState extends State<FoodAnalysisScreen> {
  File? _image;
  final picker = ImagePicker();
  bool isLoading = false;
  String? resultText;
  late OpenAI openAI;

  @override
  void initState() {
    super.initState();
    // WARNING: API key stored client-side is a security risk!
    // TODO: Implement backend proxy for OpenAI API calls
    openAI = OpenAI.instance.build(
        token: userStore.chatGptApiKey,
        baseOption: HttpSetup(
            receiveTimeout: const Duration(seconds: 20),
            connectTimeout: const Duration(seconds: 20)),
        enableLog: false); // Disabled to prevent API key leakage in logs
  }

  Future getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        resultText = null;
      });
      analyzeImage();
    }
  }

  Future<void> analyzeImage() async {
    if (_image == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      final bytes = await _image!.readAsBytes();
      final base64Image = base64Encode(bytes);

      final request = ChatCompleteText(
        messages: [
          {
            "role": "system",
            "content":
                "You are a professional nutritionist. Analyze the food in the image and provide an estimated breakdown of calories, protein, carbs, and fat. Also provide a brief health assessment. Format the output clearly."
          },
          {
            "role": "user",
            "content": [
              {"type": "text", "text": "Analyze this food."},
              {
                "type": "image_url",
                "image_url": {"url": "data:image/jpeg;base64,$base64Image"}
              }
            ]
          }
        ],
        maxToken: 500,
        model: Gpt4ChatModel(),
      );

      final response = await openAI.onChatCompletion(request: request);

      setState(() {
        resultText =
            response?.choices.first.message?.content ?? "No analysis returned.";
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Error in food analysis: $e");
      }
      setState(() {
        resultText = "Could not analyze food. Please try again.";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget("AI Food Analyst", context: context),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            if (_image != null)
              Image.file(_image!,
                      height: 300, width: double.infinity, fit: BoxFit.cover)
                  .cornerRadiusWithClipRRect(16)
            else
              Container(
                height: 300,
                width: double.infinity,
                decoration: boxDecorationWithRoundedCorners(
                  backgroundColor: appStore.isDarkMode
                      ? cardDarkColor
                      : Colors.grey.shade200,
                  borderRadius: radius(16),
                ),
                child: Icon(Icons.camera_alt, size: 50, color: Colors.grey),
              ).onTap(() {
                showModalBottomSheet(
                    context: context,
                    builder: (context) {
                      return Wrap(children: [
                        ListTile(
                          leading: Icon(Icons.camera),
                          title: Text('Camera'),
                          onTap: () {
                            finish(context);
                            getImage(ImageSource.camera);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.image),
                          title: Text('Gallery'),
                          onTap: () {
                            finish(context);
                            getImage(ImageSource.gallery);
                          },
                        ),
                      ]);
                    });
              }),
            24.height,
            if (isLoading)
              Loader()
            else if (resultText != null)
              Container(
                padding: EdgeInsets.all(16),
                decoration: boxDecorationWithRoundedCorners(
                    backgroundColor:
                        appStore.isDarkMode ? cardDarkColor : whiteColor,
                    borderRadius: radius(16),
                    border:
                        Border.all(color: primaryColor.withValues(alpha: 0.3))),
                child: Text(resultText!, style: primaryTextStyle(size: 16)),
              ),
            24.height,
            AppButton(
              text: "Take Photo",
              width: context.width(),
              color: primaryColor,
              onTap: () {
                getImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
