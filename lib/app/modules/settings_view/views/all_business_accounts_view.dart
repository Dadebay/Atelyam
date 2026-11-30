import 'package:atelyam/app/modules/settings_view/components/business_acc_card.dart';
import 'package:atelyam/app/modules/settings_view/views/business_acc_components_view/create_business_account_view.dart';
import 'package:atelyam/app/modules/settings_view/views/business_acc_components_view/edit_business_account_view.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';

class AllBusinessAccountsView extends StatefulWidget {
  AllBusinessAccountsView({super.key});

  @override
  State<AllBusinessAccountsView> createState() => _AllBusinessAccountsViewState();
}

class _AllBusinessAccountsViewState extends State<AllBusinessAccountsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: _appBar(),
      body: getBusinessAccounts(), // TabBarView yerine direkt liste
    );
  }

  PreferredSizeWidget _appBar() {
    return ProfileAppBar(title: 'all_business_accounts'.tr);
  }

  Widget getBusinessAccounts() {
    return FutureBuilder<List<GetMyStatusModel>?>(
      future: BusinessUserService().getMyStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return EmptyStates().loadingData();
        } else if (snapshot.hasError) {
          return EmptyStates().errorData(snapshot.error.toString());
        } else if (snapshot.hasData) {
          if (snapshot.data!.isEmpty) {
            return Column(
              children: [
                Expanded(
                  child: EmptyStates().noDataAvailablePage(
                    textColor: ColorConstants.kPrimaryColor,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: AgreeButton(
                    onTap: () async {
                      final result = await Get.to(
                        () => CreateBusinessAccountView(),
                      );
                      if (result == true) {
                        setState(() {});
                      }
                    },
                    text: 'add_account',
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemExtent: 120,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (BuildContext context, int index) {
                    return BusinessAccCard(
                      businessUser: snapshot.data![index],
                      onTap: () async {
                        final result = await Get.to(
                          () => EditBusinessAccountView(
                            businessUser: snapshot.data![index],
                          ),
                        );
                        if (result == true) {
                          setState(() {});
                        }
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: AgreeButton(
                  onTap: () async {
                    final result = await Get.to(() => CreateBusinessAccountView());
                    if (result == true) {
                      setState(() {});
                    }
                  },
                  text: 'add_account',
                ),
              ),
            ],
          );
        }
        return EmptyStates().noDataAvailable();
      },
    );
  }
}
