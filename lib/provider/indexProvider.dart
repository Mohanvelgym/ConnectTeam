import 'package:flutter/material.dart';

class IndexProvider with ChangeNotifier {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  PageController get pageController => _pageController;

  int get currentIndex => _currentIndex;

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void jumpToPageIndex(int index) {
  _pageController.animateToPage(
    index,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );
  notifyListeners();
}
  void resetProvider() {
    _currentIndex = 0;
    // _pageController.jumpToPage(0);
    notifyListeners();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
