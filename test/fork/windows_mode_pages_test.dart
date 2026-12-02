// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// The page tests again with the Windows app's behaviour on (Windows 2):
// opening entries went blank on Windows.

import 'package:daily_you/fork/windows_shell.dart';
import 'update_41_test.dart' as u41;
import 'update3b_pages_test.dart' as u3b;
import 'update_a_test.dart' as ua;
import 'update5_test.dart' as u5;
import 'update_76_stats_test.dart' as u76;
void main() {
  WinShell.debugOverride = true;
  u41.main();
  u3b.main();
  ua.main();
  u5.main();
  u76.main();
}
