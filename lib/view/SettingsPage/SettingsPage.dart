import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:workout_helper_app_v2/controller/esp32_controller.Getx.dart';
import 'package:workout_helper_app_v2/controller/langController.Getx.dart';
import 'package:workout_helper_app_v2/functions/clearAllHabitData.dart';
import 'package:workout_helper_app_v2/functions/keyboardShortCutsPages.dart';
import 'package:workout_helper_app_v2/generated/l10n.dart';
import 'package:workout_helper_app_v2/utils/restart_widget.dart';
import 'package:workout_helper_app_v2/view/SettingsPage/widget/buildAnimatedSectionHeader.dart';
import 'package:workout_helper_app_v2/view/SettingsPage/widget/lang.dart';
import 'package:workout_helper_app_v2/view/ThemePage/ThemePage.dart';

import 'widget/buildAnimatedSettingTile.dart';

class SettingsPage extends StatefulWidget {

  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final habitController = Get.put(HabitController());

    // final ThemeController themeController = Get.find<ThemeController>();
    final LangController controllerlanguage = Get.put(LangController());

    return KeyboardListener(
      autofocus: true,
      focusNode: FocusNode(),
      onKeyEvent: (KeyEvent event) => keyboardShortCutsPages(event),

      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(S.current.SettingPageTitle),
          elevation: 0,
        ),
        body: ListView(
          children: [
            buildAnimatedSectionHeader(
              _animationController,
              context,
              S.current.Appearance,
              0,
            ),
             buildSettingCard(
            title: 'ESP32 IP Address',
            subtitle: 'Enter the IP address of your ESP32 device',
            icon: Icons.router,
            // iconColor: Colors.blue,
            child: IPInputField(),
          ),
            buildAnimatedSettingTile(
              animationController: _animationController,
              context,
              index: 1,
              icon: Icons.color_lens,
              title: 'Theme',
              subtitle: S.current.Changeapptheme,
              onTap:
                  () => Get.to(
                    () => const ThemePage(),
                    transition: Transition.rightToLeftWithFade,
                    duration: const Duration(milliseconds: 400),
                  ),
            ),

            buildAnimatedSectionHeader(
              _animationController,
              context,
              S.current.lan,
              3,
            ),

            Obx(
              () => buildAnimatedSettinglang(
                context,
                icon: Icons.language,
                currentValue: controllerlanguage.language.value,
                entries: const [
                  DropdownMenuEntry(value: "sys", label: "  System Language  "),
                  DropdownMenuEntry(value: "ar", label: "  العربية "),
                  DropdownMenuEntry(value: "en", label: "  English  "),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    await controllerlanguage.changeLanguage(value);
                      RestartWidget.restartApp(Get.context!);

                  }
                },
                textColor: Theme.of(context).colorScheme.onSecondary,
                animationController: _animationController,
                index: 2,
              ),
            ),

            buildAnimatedSectionHeader(
              _animationController,
              context,
              'Data',
              5,
            ),

            buildAnimatedSettingTile(
              animationController: _animationController,
              context,
              index: 8,
              icon: Icons.delete_outline,
              title: S.current.ClearAllData,
              subtitle: S.current.Deleteallhabitsandsettings,
              textColor: Colors.red,
              onTap: () async => await clearAppDataAndRestart(context),
            ),

            buildAnimatedSectionHeader(
              _animationController,
              context,
              S.current.About,
              9,
            ),
            buildAnimatedSettingTile(
              animationController: _animationController,
              context,
              index: 10,
              icon: Icons.info_outline,
              title: S.current.About,
              subtitle: S.current.Appversionandinformation,
              onTap: () {
                // showComingSoon(context);
              },
            ),

            const SizedBox(height: 24), // Add space at the bottom
          ],
        ),
      ),
    );
  }

  Widget buildSettingCard({
    required String title,
    required Widget child,
    String? subtitle,
    IconData? icon,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(width: 10),
                  if (icon != null)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (iconColor ?? Theme.of(context).primaryColor)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        icon,
                        color: iconColor ?? Theme.of(context).primaryColor,
                        size: 20,
                      ),
                    ),
                  if (icon != null) const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (child != const SizedBox()) const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }


}

void showComingSoon(context) {
  Get.snackbar(
    S.current.ComingSoon,
    S.current.Restorefeaturewillbeavailableinfutureupdates,
    snackPosition: SnackPosition.BOTTOM,
    duration: const Duration(seconds: 2),
    animationDuration: const Duration(milliseconds: 500),
  );
}




class IPInputField extends StatelessWidget {
  const IPInputField({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ESP32Controller>();

    final colorh = Theme.of(context).textTheme.bodyLarge?.color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13.0),
        ),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ESP32 IP Address',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              
              Container(
                        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: Colors.blue, width: 2),
        ),
                child: TextFormField(
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  controller: controller.ipInputController,
                  onChanged: controller.updateESP32IP,
                  decoration: InputDecoration(
                    prefixText: ESP32Controller.ipPrefix,
                    hintText: '  Enter IP address',
                    prefixStyle: TextStyle(
                      fontSize: 20,
                      color: colorh!.withAlpha(150),
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
