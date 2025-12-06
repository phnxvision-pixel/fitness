import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import '../utils/shared_import.dart';

class FoodScannerScreen extends StatefulWidget {
  static String tag = '/FoodScannerScreen';

  @override
  _FoodScannerScreenState createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool isScanning = true;

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  Future<void> fetchProduct(String barcode) async {
    setState(() {
      isScanning = false;
    });

    appStore.setLoading(true);

    try {
      final ProductQueryConfiguration configuration = ProductQueryConfiguration(
        barcode,
        language: OpenFoodFactsLanguage.GERMAN,
        fields: [
          ProductField.ALL,
        ],
        version: ProductQueryVersion.v3,
      );

      final ProductResultV3 result =
          await OpenFoodAPIClient.getProductV3(configuration);

      appStore.setLoading(false);

      if (result.status == ProductResultV3.statusSuccess) {
        showProductDialog(result.product);
      } else {
        toast("Product not found");
        setState(() {
          isScanning = true;
        });
      }
    } catch (e) {
      appStore.setLoading(false);
      toast("Error fetching product: $e");
      setState(() {
        isScanning = true;
      });
    }
  }

  void showProductDialog(Product? product) {
    if (product == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: boxDecorationWithRoundedCorners(
            borderRadius: radiusOnly(topLeft: 20, topRight: 20),
            backgroundColor: appStore.isDarkMode ? cardDarkColor : whiteColor,
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (product.imageFrontUrl != null)
                    cachedImage(product.imageFrontUrl,
                            height: 80, width: 80, fit: BoxFit.cover)
                        .cornerRadiusWithClipRRect(10),
                  16.width,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.productName ?? "Unknown Product",
                          style: boldTextStyle(size: 18)),
                      4.height,
                      Text(product.brands ?? "", style: secondaryTextStyle()),
                    ],
                  ).expand(),
                ],
              ),
              16.height,
              Text("Nutritional Info (per 100g)", style: boldTextStyle()),
              8.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _nutrientItem("Calories",
                      "${product.nutriments?.getValue(Nutrient.energyKCal, PerSize.oneHundredGrams)?.toStringAsFixed(0) ?? '-'} kcal"),
                  _nutrientItem("Protein",
                      "${product.nutriments?.getValue(Nutrient.proteins, PerSize.oneHundredGrams)?.toStringAsFixed(1) ?? '-'} g"),
                  _nutrientItem("Carbs",
                      "${product.nutriments?.getValue(Nutrient.carbohydrates, PerSize.oneHundredGrams)?.toStringAsFixed(1) ?? '-'} g"),
                  _nutrientItem("Fat",
                      "${product.nutriments?.getValue(Nutrient.fat, PerSize.oneHundredGrams)?.toStringAsFixed(1) ?? '-'} g"),
                ],
              ),
              24.height,
              AppButton(
                text: "Close",
                width: context.width(),
                color: primaryColor,
                onTap: () {
                  finish(context);
                  setState(() {
                    isScanning = true;
                  });
                },
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      setState(() {
        isScanning = true;
      });
    });
  }

  Widget _nutrientItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: boldTextStyle(color: primaryColor)),
        Text(label, style: secondaryTextStyle(size: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget("Scan Food", context: context),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (!isScanning) return;
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  fetchProduct(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: primaryColor, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Text(
              "Point camera at a barcode",
              textAlign: TextAlign.center,
              style: boldTextStyle(color: Colors.white, size: 16),
            ),
          ),
          Observer(builder: (context) {
            return Loader().visible(appStore.isLoading);
          }),
        ],
      ),
    );
  }
}
