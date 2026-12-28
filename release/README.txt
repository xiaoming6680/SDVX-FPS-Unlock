SDVX FPS Unlock
https://github.com/xiaoming6680/SDVX-FPS-Unlock

==================================== 中文 ====================================

解除 SOUND VOLTEX（KFC）在 spice2x 下的 120 帧内部限帧，目标帧数可任意填写（60-1000）。
补丁只在游戏运行时写入内存，不修改任何游戏文件。实验性：个别动画可能变快，感觉不对就改回 120。

安装
1. 完全退出游戏、启动器（包括托盘）和 spice2x 设置窗口。
2. 把本文件夹放进游戏根目录（含 contents 的那一层），双击 install.bat。
3. 输入目标帧数后回车（直接回车用显示器最高刷新率）。
   尽量填安装器列出的、显示器支持的刷新率，不要用和显示器不符的帧数：不符时画面会不顺滑或撕裂，
   竖屏显示器上 Live2D 角色动画还会变快或变慢。
4. 安装器会自动在 spice2x 里选好三个补丁，高于 120 帧时还会打开选曲界面旋钮修复（Knob Fix for High FPS），
   竖屏时确认全屏支持该刷新率后，安装器会设置 Monitor Refresh Rate。想换帧数就重新运行 install.bat。
5. 若提示启动器会清空 Monitor Refresh Rate，输入 y 关闭显示器兼容模式，主副屏刷新率交给 spice2x 管理。
   安装完成后重新打开启动器。要保留兼容模式，请在启动器里设置主屏刷新率。

要还原，请完全退出游戏、启动器和设置窗口，双击 restore.bat 并确认。安装器改过的显示器兼容模式也会还原。
安装后在 F4 里改的其他设置不受影响。
只想改回 120 帧：重新运行 install.bat 输入 120。
改了帧数后启动不了：重新运行 install.bat 填 120。
反馈问题请到项目主页提交 issue，并附上 contents\log.txt。
常见问题和原理见项目主页。

免责声明：本项目与 KONAMI 无关，不包含任何游戏文件；仅供个人学习研究，请勿用于官方联网服务；
按「原样」提供，不附带任何担保，使用后果自负。

=================================== English ==================================

Lifts the internal 120 FPS cap of SOUND VOLTEX (KFC) on spice2x: any target frame rate (60-1000).
Patches are applied in memory at launch; no game files are modified. Experimental: some animations
may run faster. Switch back to 120 if gameplay feels off.

Install
1. Exit the game, the launcher (including the tray icon) and the spice2x settings window.
2. Put this folder in the game folder (the one containing "contents") and run install.bat.
3. Type a target FPS and press Enter (Enter alone uses the monitor's highest refresh rate).
   Pick one of the refresh rates the installer lists; avoid frame rates that do not match your
   monitor. A mismatch stutters or tears, and on portrait monitors Live2D animations also run
   too fast or slow.
4. The installer selects all three patches in spice2x, turns on the menu knob fix
   (Knob Fix for High FPS) above 120 FPS and sets Monitor Refresh Rate on portrait monitors
   when fullscreen support is verified. Run install.bat again to change the frame rate.
5. If warned that the launcher clears Monitor Refresh Rate, enter y to turn off display
   compatibility mode and let spice2x control both monitors. Reopen the launcher after installing.
   To keep compatibility mode, set the main refresh rate in the launcher.

To undo the install, exit the game, launcher and settings window, run restore.bat and confirm.
This restores any display compatibility change and keeps other F4 settings you edited later.
To go back to 120 FPS, run install.bat again and enter 120.
Game does not start after changing the frame rate: run install.bat again and enter 120.
To report a problem, open an issue on the project page and attach contents\log.txt.
See the project page for troubleshooting and details.

Disclaimer: not affiliated with KONAMI; contains no game files; for personal, educational use only;
do not use with official online services. Provided "as is", without warranty. Use at your own risk.

=================================== License ==================================

MIT License

Copyright (c) 2026 SDVX-FPS-Unlock contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
