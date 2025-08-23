import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'modern_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  final bool isInTabView;
  
  const ProfileScreen({
    super.key, 
    this.isInTabView = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ModernProfileScreen(isInTabView: isInTabView);
  }
}
