import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/add_cancel_all.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/add_services_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/add_slot_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/add_timing_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/ads_managing_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/ads_publish_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/analytics_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/cities_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/complaint_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/firebase_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/individual_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/individual_cities_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/individual_profile_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/notification_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/packages_specialist_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/premium_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/previous_appointments_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/product_order_details_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/register_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/salon_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/add_packages_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/add_stylist_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/app_pages_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/appointment_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/calendar_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/chat_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/contact_us_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/create_products_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/partner_affiliates_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/product_detail_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/profile_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/gallary_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/history_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/inbox_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/languages_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/login_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/order_details_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/packages_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/products_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/profile_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/review_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/packages_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/services_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/services_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/services_names_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/slot_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/splash_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/stylist_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/shop_categories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/shop_subcategories_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/product/binding/product_signup_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/signup_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/stylist_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/stylist_services_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/tabs_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/verify_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/binding/withdrawals_binding.dart';
import 'package:ultimate_salon_owner_flutter/app/view/add_services.dart';
import 'package:ultimate_salon_owner_flutter/app/view/add_slot.dart';
import 'package:ultimate_salon_owner_flutter/app/view/add_timing.dart';
import 'package:ultimate_salon_owner_flutter/app/view/ads_managing.dart';
import 'package:ultimate_salon_owner_flutter/app/view/ads_publish.dart';
import 'package:ultimate_salon_owner_flutter/app/view/analytics.dart';
import 'package:ultimate_salon_owner_flutter/app/view/appointment_history.dart';
import 'package:ultimate_salon_owner_flutter/app/view/cancelAllAppointments.dart';
import 'package:ultimate_salon_owner_flutter/app/view/cities_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/complaints.dart';
import 'package:ultimate_salon_owner_flutter/app/view/coupons.dart';
import 'package:ultimate_salon_owner_flutter/app/view/timed_offers.dart';
import 'package:ultimate_salon_owner_flutter/app/view/connect_links.dart';
import 'package:ultimate_salon_owner_flutter/app/view/error.dart';
import 'package:ultimate_salon_owner_flutter/app/view/firebase.dart';
import 'package:ultimate_salon_owner_flutter/app/view/individual_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/individual_cities.dart';
import 'package:ultimate_salon_owner_flutter/app/view/profile_individual.dart';
import 'package:ultimate_salon_owner_flutter/app/view/notifications.dart';
import 'package:ultimate_salon_owner_flutter/app/view/crm.dart';
import 'package:ultimate_salon_owner_flutter/app/view/packages_specialist.dart';
import 'package:ultimate_salon_owner_flutter/app/view/premium.dart';
import 'package:ultimate_salon_owner_flutter/app/view/previous_appointments.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/product_order_details.dart';
import 'package:ultimate_salon_owner_flutter/app/view/register_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/salon_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/add_packages.dart';
import 'package:ultimate_salon_owner_flutter/app/view/add_stylist.dart';
import 'package:ultimate_salon_owner_flutter/app/view/app_pages.dart';
import 'package:ultimate_salon_owner_flutter/app/view/appointment.dart';
import 'package:ultimate_salon_owner_flutter/app/view/calendar.dart';
import 'package:ultimate_salon_owner_flutter/app/view/chat.dart';
import 'package:ultimate_salon_owner_flutter/app/view/contact_us.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/create_product.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/partner_affiliates.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/product_detail.dart';
import 'package:ultimate_salon_owner_flutter/app/view/profile_business.dart';
import 'package:ultimate_salon_owner_flutter/app/view/gallary.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/product_order_listing.dart';
import 'package:ultimate_salon_owner_flutter/app/view/inbox.dart';
import 'package:ultimate_salon_owner_flutter/app/view/languages.dart';
import 'package:ultimate_salon_owner_flutter/app/view/login.dart';
import 'package:ultimate_salon_owner_flutter/app/view/order_details.dart';
import 'package:ultimate_salon_owner_flutter/app/view/packages.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/products.dart';
import 'package:ultimate_salon_owner_flutter/app/view/profile_menu.dart';
import 'package:ultimate_salon_owner_flutter/app/view/review.dart';
import 'package:ultimate_salon_owner_flutter/app/view/packages_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/service_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/service_names.dart';
import 'package:ultimate_salon_owner_flutter/app/view/services.dart';
import 'package:ultimate_salon_owner_flutter/app/view/slot.dart';
import 'package:ultimate_salon_owner_flutter/app/view/splash.dart';
import 'package:ultimate_salon_owner_flutter/app/view/stylist_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/shop_categories.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/shop_subcategories.dart';
import 'package:ultimate_salon_owner_flutter/app/view/signup.dart';
import 'package:ultimate_salon_owner_flutter/app/view/stylist.dart';
import 'package:ultimate_salon_owner_flutter/app/view/stylist_services.dart';
import 'package:ultimate_salon_owner_flutter/app/view/tabs.dart';
import 'package:ultimate_salon_owner_flutter/app/product/view/product_signup.dart';
import 'package:ultimate_salon_owner_flutter/app/view/verify.dart';

import '../backend/binding/coupons_binding.dart';
import '../backend/binding/timed_offers_binding.dart';
import '../backend/binding/connect_links_binding.dart';
import '../backend/binding/facilities_binding.dart';
import '../backend/binding/holiday_binding.dart';
import '../view/facilities.dart';
import '../view/holiday.dart';
import '../view/withdrawals.dart';

class AppRouter {
  static const String initial = '/';
  static const String verifyRoutes = '/verify';
  static const String signUpRoutes = '/signup';
  static const String productSignUpRoutes = '/product_signup';
  static const String tabRoutes = '/tabs';
  static const String appointmentRoutes = '/appointment';
  static const String calendarRoutes = '/calendar';
  static const String inboxRoutes = '/inbox';
  static const String adsRoutes = '/ads';
  static const String adsManageRoutes = '/adsManage';

  static const String withdrawalsRoutes = '/withdrawals';
  static const String cancelAllAppointmentsRoute =
      '/cancelAllAppointmentsRoute';

  static const String couponsRoutes = '/coupons';
  static const String timedOffersRoutes = '/timed_offers';
  static const String connectLinksRoutes = '/connect_links';
  static const String facilities = '/facilities';

  static const String profileRoutes = '/profile';
  static const String orderDetailsRoutes = '/order_details';
  static const String chatRoutes = '/chat';
  static const String historyRoutes = '/history';
  static const String stylistRoutes = '/stylist';
  static const String addStylistRoutes = '/add_stylist';
  static const String stylistCategoriesRoutes = '/select_stylist';
  static const String stylistServicesRoutes = '/select_service_stylist';

  static const String profileCategoriesRoutes = '/profile_categories';
  static const String addTimingRoutes = '/timing';
  static const String gallaryRoutes = '/gallary';
  static const String reviewRoutes = '/review';
  static const String languagesRoutes = '/languages';
  static const String contactUsRoutes = '/contact_us';
  static const String appPagesRoutes = '/app_pages';
  static const String packagesRoutes = '/packages';
  static const String addPackagesRoutes = '/add_packages';
  static const String packagesCategoriesRoutes = '/select_packages';
  static const String productsRoutes = '/products';
  static const String complaintRoutes = '/complaint';

  static const String createProductsRoutes = '/create_products';
  static const String partnerAffiliatesRoutes = '/partner_affiliates';
  static const String productDetailRoutes = '/product_detail';
  static const String shopCategoriesRoutes = '/shop_categories';
  static const String shopSubCategoriesRoutes = '/shop_subcategories';
  static const String salonCategoriesRoutes = '/salon_categories';
  static const String citiesCategoriesRoutes = '/select_cities';
  static const String slotRoutes = '/slot';
  static const String addSlotRoutes = '/add_slot';
  static const String servicesRoutes = '/services';
  static const String addServicesRoutes = '/add_services';
  static const String servicesCategoriesRoutes = '/services_categories';
  static const String servicesNamesRoutes = '/services_names';
  static const String premiumRoutes = '/premium_routes';

  static const String packagesSpecialistRoutes = '/packages_specialist';
  static const String individualProfileRoutes = '/individual_profile';
  static const String individualProfileCategoriesRoutes =
      '/individual_profile_categories';
  static const String individualCitiesRoutes = '/individual_cities';
  static const String errorRoutes = '/error';
  static const String splash = '/splash';
  static const String analyticsRoutes = '/analytics';
  static const String firebaseRoutes = '/firebase_auth';
  static const String productOrderDetailsRoutes = '/product_order_details';
  static const String registerCategoriesRoutes = '/register_categories';
  static const String holidays = '/holidays';
  static const String notifications = '/notifications';
  static const String crm = '/crm';
  static const String previousAppointmentRoutes = '/previousAppointmentRoutes';

  static String getInitialRoute() => initial;
  static String getFacilities() => facilities;

  static String getVerifyRoute() => verifyRoutes;
  static String getNotifications() => notifications;
  static String getCrmRoute() => crm;

  static String getSignUpRoute() => signUpRoutes;
  static String getProductSignUpRoute() => productSignUpRoutes;
  static String getTabRoute() => tabRoutes;
  static String getAppointmentRoute() => appointmentRoutes;
  static String getCalendarRoute() => calendarRoutes;
  static String getInboxRoute() => inboxRoutes;
  static String getAdsRoute() => adsRoutes;
  static String getAdsManageRoute() => adsManageRoutes;
  static String getWithdrawalsRoute() => withdrawalsRoutes;
  static String getCancelAllAppointmentsRoute() => cancelAllAppointmentsRoute;

  static String getCouponsRoute() => couponsRoutes;
  static String getTimedOffersRoute() => timedOffersRoutes;
  static String getConnectLinksRoute() => connectLinksRoutes;
  static String getProfileRoute() => profileRoutes;
  static String getOrderDetailsRoute() => orderDetailsRoutes;
  static String getChatRoute() => chatRoutes;
  static String getHistoryRoute() => historyRoutes;
  static String getStylistRoute() => stylistRoutes;
  static String getAddStylistRoute() => addStylistRoutes;
  static String getStylistCategoriesRoute() => stylistCategoriesRoutes;
  static String getStylistServiceRoute() => stylistServicesRoutes;

  static String getProfileCategoriesRoute() => profileCategoriesRoutes;
  static String getAddTimingRoute() => addTimingRoutes;
  static String getGallaryRoute() => gallaryRoutes;
  static String getReviewRoute() => reviewRoutes;
  static String getLanguagesRoute() => languagesRoutes;
  static String getContactUsRoute() => contactUsRoutes;
  static String getAppPagesRoute() => appPagesRoutes;
  static String getPackagesRoute() => packagesRoutes;
  static String getAddPackagesRoute() => addPackagesRoutes;
  static String getPackagesCategoriesRoute() => packagesCategoriesRoutes;
  static String getProductsRoute() => productsRoutes;
  static String getComplaintRoute() => complaintRoutes;

  static String getCreateProductsRoute() => createProductsRoutes;
  static String getPartnerAffiliatesRoute() => partnerAffiliatesRoutes;
  static String getProductDetailRoute() => productDetailRoutes;
  static String getShopCategoriesRoute() => shopCategoriesRoutes;
  static String getShopSubCategoriesRoute() => shopSubCategoriesRoutes;
  static String getSalonCategoriesRoute() => salonCategoriesRoutes;
  static String getCitiesCategoriesRoute() => citiesCategoriesRoutes;
  static String getSlotRoute() => slotRoutes;
  static String getAddSlotRoute() => addSlotRoutes;
  static String getServicesRoute() => servicesRoutes;
  static String getAddServicesRoute() => addServicesRoutes;
  static String getServicesCategoriesRoute() => servicesCategoriesRoutes;
  static String getServicesNamesRoute() => servicesNamesRoutes;
  static String getPremiumRoute() => premiumRoutes;

  static String getPreviousAppointmentsRoute() => previousAppointmentRoutes;

  static String getPackagesSpecialistRoute() => packagesSpecialistRoutes;
  static String getIndividualProfileRoute() => individualProfileRoutes;
  static String getIndividualProfileCategoriesRoute() =>
      individualProfileCategoriesRoutes;
  static String getIndividualCitiesRoute() => individualCitiesRoutes;
  static String getErrorRoutes() => errorRoutes;
  static String getSplashRoutes() => splash;
  static String getAnalyticsRoutes() => analyticsRoutes;
  static String getFirebaseAuthRoutes() => firebaseRoutes;
  static String getProductOrderDetailsRoutes() => productOrderDetailsRoutes;
  static String getRegisterCategoriesRoutes() => registerCategoriesRoutes;

  static String getHolidayRoutes() => holidays;

  static List<GetPage> routes = [
    GetPage(
        name: initial,
        page: () => const LoginScreen(),
        binding: LoginBinding()),
    GetPage(
        name: verifyRoutes,
        page: () => const VerifyScreen(),
        binding: VerifyBinding()),
    GetPage(
        name: signUpRoutes,
        page: () => const SignUpScreen(),
        binding: SignUpBinding()),
    GetPage(
        name: productSignUpRoutes,
        page: () => const ProductSignupScreen(),
        binding: ProductSignupBinding()),
    GetPage(
        name: tabRoutes, page: () => const TabScreen(), binding: TabsBinding()),
    GetPage(
        name: appointmentRoutes,
        page: () => const AppointmentScreen(),
        binding: AppointmentBinding()),
    GetPage(
        name: holidays,
        page: () => const HolidayScreen(),
        binding: HolidayBinding()),
    GetPage(
        name: calendarRoutes,
        page: () => const CalendarScreen(),
        binding: CalendarsBinding()),
    GetPage(
        name: inboxRoutes,
        page: () => const InboxScreen(),
        binding: InboxBinding()),
    GetPage(
        name: individualProfileRoutes,
        page: () => const IndividualProfileScreen(),
        binding: IndividualProfileBinding()),
    GetPage(
        name: adsRoutes,
        page: () => const AdsPublishScreen(),
        binding: AdsPublishBinding()),
    GetPage(
        name: adsManageRoutes,
        page: () => const AdsManageScreen(),
        binding: AdsManagingBinding()),
    GetPage(
        name: withdrawalsRoutes,
        page: () => const WithdrawalsScreen(),
        binding: WithdrawalsBinding()),
    GetPage(
        name: cancelAllAppointmentsRoute,
        page: () => const CancelAllAppointmentScreen(),
        binding: CancelAllBinding()),
    GetPage(
        name: couponsRoutes,
        page: () => const CouponsScreen(),
        binding: CouponsBinding()),
    GetPage(
        name: timedOffersRoutes,
        page: () => const TimedOffersScreen(),
        binding: TimedOffersBinding()),
    GetPage(
        name: connectLinksRoutes,
        page: () => const ConnectLinksScreen(),
        binding: ConnectLinksBinding()),
    GetPage(
        name: facilities,
        page: () => const FacilitiesScreen(),
        binding: FacilitiesBinding()),
    GetPage(
        name: profileRoutes,
        page: () => const ProfileScreen(),
        binding: ProfileBinding()),
    GetPage(
        name: orderDetailsRoutes,
        page: () => const OrderDetailsScreen(),
        binding: OrderDetailsBinding()),
    GetPage(
        name: chatRoutes,
        page: () => const ChatScreen(),
        binding: ChatBinding()),
    GetPage(
        name: historyRoutes,
        page: () => const HistoryScreen(),
        binding: HistoryBinding()),
    GetPage(
        name: stylistRoutes,
        page: () => const StylistScreen(),
        binding: StylistBinding()),
    GetPage(
        name: addStylistRoutes,
        page: () => const AddStylistScreen(),
        binding: AddStylistBinding()),
    GetPage(
        name: stylistCategoriesRoutes,
        page: () => const StylistCategoriesScreen(),
        binding: StylistCategoriesBinding()),
    GetPage(
        name: stylistServicesRoutes,
        page: () => const StylistServicesScreen(),
        binding: StylistServicesBinding()),
    GetPage(
        name: profileCategoriesRoutes,
        page: () => const ProfileCategoriesScreen(),
        binding: ProfileCategoriesBinding()),
    GetPage(
        name: addTimingRoutes,
        page: () => const AddTimingScreen(),
        binding: AddTimingBinding(),
        fullscreenDialog: true),
    GetPage(
        name: gallaryRoutes,
        page: () => const GallaryScreen(),
        binding: GallaryBinding()),
    GetPage(
        name: reviewRoutes,
        page: () => const ReviewScreen(),
        binding: ReviewBinding()),
    GetPage(
        name: reviewRoutes,
        page: () => const ReviewScreen(),
        binding: ReviewBinding()),
    GetPage(
        name: languagesRoutes,
        page: () => const LanguagesScreen(),
        binding: LanguagesBinding()),
    GetPage(
        name: contactUsRoutes,
        page: () => const ContactUsScreen(),
        binding: ContactUsBinding()),
    GetPage(
        name: appPagesRoutes,
        page: () => const AppPagesScreen(),
        binding: AppPagesBinding()),
    GetPage(
        name: packagesRoutes,
        page: () => const PackagesScreen(),
        binding: PackagesBinding()),
    GetPage(
        name: addPackagesRoutes,
        page: () => const AddPackagesScreen(),
        binding: AddPackagesBinding()),
    GetPage(
        name: packagesCategoriesRoutes,
        page: () => const PackagesCategoriesScreen(),
        binding: PackagesCategoriesBinding()),
    GetPage(
        name: productsRoutes,
        page: () => const ProductsScreen(),
        binding: ProductsBinding()),
    GetPage(
        name: complaintRoutes,
        page: () => const ComplaintsScreen(),
        binding: ComplaintBinding()),
    GetPage(
        name: createProductsRoutes,
        page: () => const CreateProductsScreen(),
        binding: CretaeProductsBinding()),
    GetPage(
        name: partnerAffiliatesRoutes,
        page: () => const PartnerAffiliatesScreen(),
        binding: PartnerAffiliatesBinding()),
    GetPage(
        name: productDetailRoutes,
        page: () => const ProductDetailScreen(),
        binding: ProductDetailBinding()),
    GetPage(
        name: shopCategoriesRoutes,
        page: () => const ShopCategoriesScreen(),
        binding: ShopCategoriesBinding()),
    GetPage(
        name: shopSubCategoriesRoutes,
        page: () => const ShopSubCategoriesScreen(),
        binding: ShopSubCategoriesBinding()),
    GetPage(
        name: salonCategoriesRoutes,
        page: () => const SalonCategoriesScreen(),
        binding: SalonCategoriesBinding()),
    GetPage(
        name: citiesCategoriesRoutes,
        page: () => const CitiesCategoriesScreen(),
        binding: CitiesCategoriesBinding()),
    GetPage(
        name: slotRoutes,
        page: () => const SlotScreen(),
        binding: SlotBinding()),
    GetPage(
        name: addSlotRoutes,
        page: () => const AddSlotScreen(),
        binding: AddSlotBinding()),
    GetPage(
        name: addServicesRoutes,
        page: () => const AddServicesScreen(),
        binding: AddServicesBinding()),
    GetPage(
        name: servicesRoutes,
        page: () => const ServicesScreen(),
        binding: ServicesBinding()),
    GetPage(
        name: servicesCategoriesRoutes,
        page: () => const ServiceCategoriesScreen(),
        binding: ServicesCategoriesBinding()),
    GetPage(
        name: servicesNamesRoutes,
        page: () => const ServiceNamesScreen(),
        binding: ServicesNamesBinding()),
    GetPage(
        name: premiumRoutes,
        page: () => const PremiumScreen(),
        binding: PremiumBinding()),
    GetPage(
        name: packagesSpecialistRoutes,
        page: () => const PackagesSpecialistScreen(),
        binding: PackagesSpecialistBinding()),
    GetPage(
        name: previousAppointmentRoutes,
        page: () => const PreviousAppointmentsScreen(),
        binding: PreviousAppointmentsBinding()),
    GetPage(
        name: individualProfileCategoriesRoutes,
        page: () => const IndividualCategoriesScreen(),
        binding: IndividualProfileCategoriesBinding()),
    GetPage(
        name: individualCitiesRoutes,
        page: () => const IndividualCitiesScreen(),
        binding: IndividualCitiesBinding()),
    GetPage(name: errorRoutes, page: () => const ErrorScreen()),
    GetPage(
        name: splash,
        page: () => const SplashScreen(),
        binding: SplashBinding()),
    GetPage(
        name: notifications,
        page: () => const NotificationScreen(),
        binding: NotificationBinding()),
    GetPage(name: crm, page: () => const CrmScreen()),
    GetPage(
        name: analyticsRoutes,
        page: () => const AnalyticScreen(),
        binding: AnalyticsBinding()),
    GetPage(
        name: firebaseRoutes,
        page: () => const FirebaseVerificationScreen(),
        binding: FirebaseBinding(),
        fullscreenDialog: true),
    GetPage(
        name: productOrderDetailsRoutes,
        page: () => const ProductOrderDetailScreen(),
        binding: ProductOrderDetailsBinding()),
    GetPage(
        name: registerCategoriesRoutes,
        page: () => const RegisterCategoryScreen(),
        binding: RegisterCategoriesBinding(),
        fullscreenDialog: true)
  ];
}
