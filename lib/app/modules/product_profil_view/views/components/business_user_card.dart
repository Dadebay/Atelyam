import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:hugeicons/hugeicons.dart';

class BusinessUserCard extends StatelessWidget {
  const BusinessUserCard({
    required this.businessUserModel,
    required this.productModel,
    required this.businessUserID,
    Key? key,
  }) : super(key: key);

  final BusinessUserModel businessUserModel;
  final ProductModel productModel;
  final String? businessUserID;

  @override
  Widget build(BuildContext context) {
    final address = businessUserModel.address?.trim() ?? '';
    return Material(
      color: ColorConstants.surfaceColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          if (productModel.user.toString() == businessUserID.toString()) {
            Get.back();
          } else {
            Get.to(
              () => BusinessUserProfileView(
                categoryID: businessUserModel.userID!,
                businessUserModelFromOutside: businessUserModel,
                whichPage: 'popular',
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: WidgetsMine().customCachedImage(businessUserModel.backPhoto),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      businessUserModel.businessName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ColorConstants.kPrimaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(HugeIcons.strokeRoundedLocation01, size: 14, color: ColorConstants.mutedTextColor),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ColorConstants.mutedTextColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(HugeIcons.strokeRoundedArrowRight01, size: 18, color: ColorConstants.kPrimaryColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
