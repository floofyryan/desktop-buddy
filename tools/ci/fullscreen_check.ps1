param([long]$buddy, [string]$out)
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public class W {
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern void keybd_event(byte v, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
}
'@
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [IntPtr]$buddy
New-Item -ItemType Directory -Force -Path $out | Out-Null

function Report($what) {
  $fg = [W]::GetForegroundWindow()
  $cls = New-Object Text.StringBuilder 128; [W]::GetClassName($fg, $cls, 128) | Out-Null
  $line = "RESULT $what : buddy_visible=$([W]::IsWindowVisible($b)) foreground_is_buddy=$($fg -eq $b) foreground='$cls'"
  Add-Content -Path (Join-Path $out "results.txt") -Value $line
  [Console]::Error.WriteLine($line)
  $line
}
function Shot($name) {
  $s = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $s.Width, $s.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($s.Location, [System.Drawing.Point]::Empty, $s.Size)
  $bmp.Save((Join-Path $out "$name.png"))
}
function Front($h) {
  [W]::SetForegroundWindow($h) | Out-Null
  if ([W]::GetForegroundWindow() -ne $h) {
    # Another program's in front: a tap of Alt lets this one bring a window forward.
    [W]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [W]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
    [W]::SetForegroundWindow($h) | Out-Null
  }
}
function Pump($ms) {
  $end = (Get-Date).AddMilliseconds($ms)
  while ((Get-Date) -lt $end) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 50 }
}

"screen: $([System.Windows.Forms.Screen]::PrimaryScreen.Bounds) monitors: $([System.Windows.Forms.Screen]::AllScreens.Count)"
Report "1 before"
Shot "1_before"

# A borderless window covering the whole screen, as a game or a video in full screen.
$form = New-Object System.Windows.Forms.Form
$form.FormBorderStyle = 'None'
$form.StartPosition = 'Manual'
$form.Bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$form.BackColor = [System.Drawing.Color]::DarkSlateBlue
$form.Text = 'Full screen test'
$form.Show()
Front $form.Handle
Pump 5000
Report "2 full screen"
Shot "2_fullscreen"

$form.Close()
Pump 4000
Report "3 after full screen"
Shot "3_after"

# Full screen again, then switch to another window (Alt-Tab).
$form2 = New-Object System.Windows.Forms.Form
$form2.FormBorderStyle = 'None'; $form2.StartPosition = 'Manual'
$form2.Bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$form2.BackColor = [System.Drawing.Color]::DarkGreen; $form2.Text = 'Full screen test 2'
$small = New-Object System.Windows.Forms.Form
$small.StartPosition = 'Manual'; $small.Bounds = New-Object System.Drawing.Rectangle 100, 100, 500, 300
$small.Text = 'Small window'
$small.Show()
$form2.Show()
Front $form2.Handle
Pump 4000
Report "4 full screen again"
Add-Content -Path (Join-Path $out "results.txt") -Value "step 5 starting"
Front $small.Handle
Pump 4000
Report "5 switched to a small window"
Shot "5_switched"
$form2.Close(); $small.Close()
Pump 1000

# A maximised ordinary window (with a title bar) leaves the buddy be.
Add-Content -Path (Join-Path $out "results.txt") -Value "step 6 starting"
$max = New-Object System.Windows.Forms.Form
$max.Text = 'Maximised window'
$max.WindowState = 'Maximized'
$max.Show()
Front $max.Handle
Pump 4000
Report "6 maximised window"
Shot "6_maximised"
$max.Close()
Pump 2000
Report "7 end"
