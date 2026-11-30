import 'package:atelyam/app/data/models/business_user_model.dart';
import 'package:atelyam/app/data/service/business_user_service.dart';
import 'package:atelyam/app/modules/home_view/components/business_users/brend_card.dart';
import 'package:atelyam/app/modules/home_view/views/widgets/home_shimmer.dart';
import 'package:atelyam/app/product/custom_widgets/listview_top_name_and_icon.dart';
import 'package:atelyam/app/product/empty_states/empty_states.dart';
import 'package:flutter/material.dart';

class BusinessUsersHomeView extends StatelessWidget {
  const BusinessUsersHomeView({super.key});

  static const double cardWidth = 168;
  static const double cardHeight = 236;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<BusinessUserModel>?>(
      future: BusinessUserService().fetchPopularBusinessAccounts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const BusinessUsersShimmer();
        } else if (snapshot.hasError) {
          return EmptyStates().errorData(snapshot.error.toString());
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final users = snapshot.data!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListviewTopNameAndIcon(text: 'most_popular_users', icon: false, onTap: () {}),
              SizedBox(
                height: cardHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  clipBehavior: Clip.none,
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: cardWidth,
                    child: BrendCard(businessUserModel: users[index]),
                  ),
                ),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
