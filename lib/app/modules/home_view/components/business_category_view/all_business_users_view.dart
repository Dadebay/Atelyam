import 'package:atelyam/app/modules/home_view/components/business_category_view/business_user_card_view.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:atelyam/app/data/service/visit_tracker.dart';

class AllBusinessUsersView extends StatefulWidget {
  final int categoryId;

  const AllBusinessUsersView({required this.categoryId, super.key});

  @override
  State<AllBusinessUsersView> createState() => _AllBusinessUsersViewState();
}

class _AllBusinessUsersViewState extends State<AllBusinessUsersView> {
  late final Future<List<BusinessUserModel>?> _users;

  @override
  void initState() {
    super.initState();
    VisitTracker.instance.record('business_category', widget.categoryId);
    _users = BusinessUserService().getBusinessAccountsByCategory(categoryID: widget.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: ProfileAppBar(title: 'commecial_users'.tr),
      body: AdaptiveLayout.centeredContent(
        child: FutureBuilder<List<BusinessUserModel>?>(
          future: _users,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return EmptyStates().loadingData();
            } else if (snapshot.hasError) {
              return EmptyStates().errorData(snapshot.error.toString());
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return EmptyStates().noDataAvailablePage(
                textColor: ColorConstants.kPrimaryColor,
              );
            }
            final List<BusinessUserModel> users = snapshot.data!;
            return LayoutBuilder(
              builder: (context, constraints) => GridView.builder(
                itemCount: users.length,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: AdaptiveLayout.gridColumns(
                    constraints.maxWidth,
                    horizontalPadding: 32,
                  ),
                  childAspectRatio: 0.74,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                ),
                itemBuilder: (context, index) => BusinessUsersCardView(
                  category: users[index],
                  categoryID: widget.categoryId,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
