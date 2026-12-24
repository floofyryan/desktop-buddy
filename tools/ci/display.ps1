# Sets the runner's screen resolution and Windows display scaling, then
# prints what Windows reports. Test branch only.
param([int]$width, [int]$height, [int]$percent)
Add-Type @'
using System; using System.Runtime.InteropServices;
public class D {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Ansi)]
  public struct DEVMODE {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmDeviceName;
    public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra; public int dmFields;
    public int dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
    public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmFormName;
    public short dmLogPixels; public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
    public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
  }
  [DllImport("user32.dll")] public static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
  [DllImport("user32.dll")] public static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);
  [DllImport("user32.dll")] public static extern int GetDpiForSystem();

  [StructLayout(LayoutKind.Sequential)] public struct LUID { public uint Low; public int High; }
  [StructLayout(LayoutKind.Sequential)] public struct PATH_SOURCE { public LUID adapterId; public uint id; public uint modeInfoIdx; public uint statusFlags; }
  [StructLayout(LayoutKind.Sequential)] public struct PATH_TARGET { public LUID adapterId; public uint id; public uint modeInfoIdx; public int tech; public int rot; public int scaling; public uint rn; public uint rd; public int scan; [MarshalAs(UnmanagedType.Bool)] public bool available; public uint statusFlags; }
  [StructLayout(LayoutKind.Sequential)] public struct PATH_INFO { public PATH_SOURCE source; public PATH_TARGET target; public uint flags; }
  [StructLayout(LayoutKind.Sequential)] public struct MODE_INFO { public int infoType; public uint id; public LUID adapterId; [MarshalAs(UnmanagedType.ByValArray, SizeConst=48)] public byte[] data; }
  [StructLayout(LayoutKind.Sequential)] public struct HEADER { public int type; public int size; public LUID adapterId; public uint id; }
  [StructLayout(LayoutKind.Sequential)] public struct DPI_GET { public HEADER header; public int minRel; public int curRel; public int maxRel; }
  [StructLayout(LayoutKind.Sequential)] public struct DPI_SET { public HEADER header; public int scaleRel; }
  [DllImport("user32.dll")] public static extern int GetDisplayConfigBufferSizes(uint flags, out uint np, out uint nm);
  [DllImport("user32.dll")] public static extern int QueryDisplayConfig(uint flags, ref uint np, [Out] PATH_INFO[] p, ref uint nm, [Out] MODE_INFO[] m, IntPtr topo);
  [DllImport("user32.dll")] public static extern int DisplayConfigGetDeviceInfo(ref DPI_GET g);
  [DllImport("user32.dll")] public static extern int DisplayConfigSetDeviceInfo(ref DPI_SET s);

  static readonly int[] Vals = {100,125,150,175,200,225,250,300,350,400,450,500};
  public static string SetScale(int percent) {
    uint np, nm; GetDisplayConfigBufferSizes(2, out np, out nm);
    var p = new PATH_INFO[np]; var m = new MODE_INFO[nm];
    int r = QueryDisplayConfig(2, ref np, p, ref nm, m, IntPtr.Zero);
    if (r != 0 || np == 0) return "QueryDisplayConfig " + r;
    var g = new DPI_GET(); g.header.type = -3; g.header.size = Marshal.SizeOf(typeof(DPI_GET));
    g.header.adapterId = p[0].source.adapterId; g.header.id = p[0].source.id;
    r = DisplayConfigGetDeviceInfo(ref g);
    if (r != 0) return "get dpi " + r;
    int rec = Math.Abs(g.minRel);  // the recommended scale's index
    int want = Array.IndexOf(Vals, percent);
    if (want < 0) return "no such scale";
    int rel = want - rec;
    string info = string.Format("allowed {0}%..{1}%, recommended {2}%, was {3}%", Vals[Math.Max(0, rec + g.minRel)],
      Vals[Math.Min(Vals.Length - 1, rec + g.maxRel)], Vals[rec], Vals[Math.Max(0, Math.Min(Vals.Length - 1, rec + g.curRel))]);
    if (rel < g.minRel || rel > g.maxRel) return info + "; " + percent + "% not allowed here";
    var s = new DPI_SET(); s.header.type = -4; s.header.size = Marshal.SizeOf(typeof(DPI_SET));
    s.header.adapterId = p[0].source.adapterId; s.header.id = p[0].source.id; s.scaleRel = rel;
    r = DisplayConfigSetDeviceInfo(ref s);
    return info + "; set " + percent + "%: " + r;
  }
}
'@
$dm = New-Object D+DEVMODE
$dm.dmSize = [Runtime.InteropServices.Marshal]::SizeOf($dm)
[D]::EnumDisplaySettings($null, -1, [ref]$dm) | Out-Null
"DISPLAY before: $($dm.dmPelsWidth)x$($dm.dmPelsHeight)"
$modes = @()
$i = 0
$m = New-Object D+DEVMODE; $m.dmSize = $dm.dmSize
while ([D]::EnumDisplaySettings($null, $i, [ref]$m)) { $modes += "$($m.dmPelsWidth)x$($m.dmPelsHeight)"; $i++ }
"DISPLAY modes: $(($modes | Sort-Object -Unique) -join ' ')"
$dm.dmPelsWidth = $width; $dm.dmPelsHeight = $height; $dm.dmFields = 0x80000 -bor 0x100000
"DISPLAY change to ${width}x${height}: $([D]::ChangeDisplaySettings([ref]$dm, 0))"
Start-Sleep 2
"DISPLAY scale: $([D]::SetScale($percent))"
Start-Sleep 3
Add-Type -AssemblyName System.Windows.Forms
$s = [System.Windows.Forms.Screen]::PrimaryScreen
"DISPLAY now: bounds=$($s.Bounds) working=$($s.WorkingArea) systemDpi=$([D]::GetDpiForSystem())"
