import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../providers/post_provider.dart';

class HomeBackend {
  HomeBackend(this.context);
  final BuildContext context;

  void init() {
    context.read<PostProvider>().listenFeed();
  }
}


