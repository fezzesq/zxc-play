// Tsukiyomi/Tools/VehRepairHelper.cs
// x64 Windows memory helper for Hassle Online vehicle HP auto-discovery & repair.
// Compiles cleanly with built-in .NET Framework 4.0 x64 csc.exe (C# 5.0).

using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Security.Cryptography;
using Microsoft.Win32;

namespace TsukiyomiVehHelper
{
    internal static class Native
    {
        public const uint PROCESS_VM_READ = 0x0010;
        public const uint PROCESS_VM_WRITE = 0x0020;
        public const uint PROCESS_VM_OPERATION = 0x0008;
        public const uint PROCESS_QUERY_INFORMATION = 0x0400;
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern bool GetVolumeInformationW(string rootPathName, System.Text.StringBuilder volumeNameBuffer, uint volumeNameSize, out uint volumeSerialNumber, out uint maxComponentLength, out uint fileSystemFlags, System.Text.StringBuilder fileSystemNameBuffer, uint fileSystemNameSize);
        public const uint STILL_ACTIVE = 259;

        public const uint MEM_COMMIT = 0x1000;
        public const uint PAGE_NOACCESS = 0x01;
        public const uint PAGE_READONLY = 0x02;
        public const uint PAGE_READWRITE = 0x04;
        public const uint PAGE_WRITECOPY = 0x08;
        public const uint PAGE_EXECUTE_READ = 0x20;
        public const uint PAGE_EXECUTE_READWRITE = 0x40;
        public const uint PAGE_EXECUTE_WRITECOPY = 0x80;
        public const uint PAGE_GUARD = 0x100;

        public const uint TH32CS_SNAPPROCESS = 0x00000002;
        public const uint TH32CS_SNAPMODULE = 0x00000008;
        public const uint TH32CS_SNAPMODULE32 = 0x00000010;

        [StructLayout(LayoutKind.Sequential)]
        public struct MEMORY_BASIC_INFORMATION
        {
            public UIntPtr BaseAddress;
            public UIntPtr AllocationBase;
            public uint AllocationProtect;
            public ushort PartitionId;
            public ushort __pad;
            public UIntPtr RegionSize;
            public uint State;
            public uint Protect;
            public uint Type;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct PROCESSENTRY32W
        {
            public uint dwSize;
            public uint cntUsage;
            public uint th32ProcessID;
            public IntPtr th32DefaultHeapID;
            public uint th32ModuleID;
            public uint cntThreads;
            public uint th32ParentProcessID;
            public int pcPriClassBase;
            public uint dwFlags;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)]
            public string szExeFile;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct MODULEENTRY32W
        {
            public uint dwSize;
            public uint th32ModuleID;
            public uint th32ProcessID;
            public uint GlblcntUsage;
            public uint ProccntUsage;
            public IntPtr modBaseAddr;
            public uint modBaseSize;
            public IntPtr hModule;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)]
            public string szModule;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)]
            public string szExePath;
        }

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern IntPtr OpenProcess(uint access, bool inherit, uint pid);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool CloseHandle(IntPtr h);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool GetExitCodeProcess(IntPtr h, out uint exitCode);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool ReadProcessMemory(IntPtr h, UIntPtr addr, byte[] buf, UIntPtr size, out UIntPtr read);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool WriteProcessMemory(IntPtr h, UIntPtr addr, byte[] buf, UIntPtr size, out UIntPtr written);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern UIntPtr VirtualQueryEx(IntPtr h, UIntPtr addr, out MEMORY_BASIC_INFORMATION mbi, UIntPtr len);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern IntPtr CreateToolhelp32Snapshot(uint flags, uint pid);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        public static extern bool Process32FirstW(IntPtr snap, ref PROCESSENTRY32W pe);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        public static extern bool Process32NextW(IntPtr snap, ref PROCESSENTRY32W pe);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        public static extern bool Module32FirstW(IntPtr snap, ref MODULEENTRY32W me);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        public static extern bool Module32NextW(IntPtr snap, ref MODULEENTRY32W me);

        [StructLayout(LayoutKind.Sequential)]
        public struct MODULEINFO
        {
            public IntPtr lpBaseOfDll;
            public uint SizeOfImage;
            public IntPtr EntryPoint;
        }

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool K32EnumProcessModulesEx(IntPtr hProcess, IntPtr[] lphModule, uint cb, out uint lpcbNeeded, uint dwFilterFlag);

        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool K32GetModuleInformation(IntPtr hProcess, IntPtr hModule, out MODULEINFO lpmodinfo, uint cb);
    }

    internal sealed class ProcCandidate
    {
        public uint Pid;
        public string Name;
        public bool HasUe4ss;
        public ulong MainBase;
        public uint MainSize;
        public int Priority;
    }

    internal sealed class TargetProcess : IDisposable
    {
        public uint Pid { get; private set; }
        public IntPtr Handle { get; private set; }
        public string ExeName { get; private set; }
        public ulong MainBase { get; private set; }
        public uint MainSize { get; private set; }
        public uint PeTimestamp { get; private set; }
        public bool HasUe4ss { get; private set; }
        public int LastWin32Error { get; private set; }
        public string LastQueryDiag { get; private set; }

        public bool IsAlive
        {
            get
            {
                if (Handle == IntPtr.Zero) return false;
                uint code;
                return Native.GetExitCodeProcess(Handle, out code) && code == Native.STILL_ACTIVE;
            }
        }

        public static bool IsValidUserAddr(ulong addr)
        {
            return addr >= 0x10000UL && addr <= 0x00007FFFFFFFFFFFUL;
        }

        private static bool InspectModules(uint pid, out ulong mainBase, out uint mainSize, out bool hasUe4ss)
        {
            mainBase = 0;
            mainSize = 0;
            hasUe4ss = false;
            IntPtr snap = IntPtr.Zero;
            for (int attempt = 0; attempt < 8; attempt++)
            {
                snap = Native.CreateToolhelp32Snapshot(Native.TH32CS_SNAPMODULE | Native.TH32CS_SNAPMODULE32, pid);
                if (snap != IntPtr.Zero && snap != new IntPtr(-1)) break;
                int err = Marshal.GetLastWin32Error();
                if (err != 24 && err != 299) break;
                Thread.Sleep(25);
            }
            if (snap == IntPtr.Zero || snap == new IntPtr(-1)) return false;
            try
            {
                Native.MODULEENTRY32W me = new Native.MODULEENTRY32W();
                me.dwSize = (uint)Marshal.SizeOf(typeof(Native.MODULEENTRY32W));
                bool first = true;
                if (Native.Module32FirstW(snap, ref me))
                {
                    do
                    {
                        if (first)
                        {
                            mainBase = (ulong)me.modBaseAddr.ToInt64();
                            mainSize = me.modBaseSize;
                            first = false;
                        }
                        string mn = me.szModule ?? "";
                        if (mn.Equals("UE4SS.dll", StringComparison.OrdinalIgnoreCase) ||
                            mn.IndexOf("UE4SS", StringComparison.OrdinalIgnoreCase) >= 0)
                        {
                            hasUe4ss = true;
                        }
                    } while (Native.Module32NextW(snap, ref me));
                }
            }
            finally
            {
                Native.CloseHandle(snap);
            }
            return mainBase != 0 && mainSize > 0;
        }

        private static bool IsCandidateName(string name)
        {
            if (string.IsNullOrEmpty(name)) return false;
            if (!name.EndsWith(".exe", StringComparison.OrdinalIgnoreCase)) return false;
            if (name.IndexOf("Hassle", StringComparison.OrdinalIgnoreCase) >= 0) return true;
            if (name.IndexOf("Win64-Shipping", StringComparison.OrdinalIgnoreCase) >= 0) return true;
            if (name.IndexOf("Radmir", StringComparison.OrdinalIgnoreCase) >= 0) return true;
            return false;
        }

        public bool Attach(ulong probeAddr)
        {
            Dispose();
            LastWin32Error = 0;

            List<ProcCandidate> cands = new List<ProcCandidate>();
            IntPtr snap = Native.CreateToolhelp32Snapshot(Native.TH32CS_SNAPPROCESS, 0);
            if (snap == IntPtr.Zero || snap == new IntPtr(-1)) return false;
            try
            {
                Native.PROCESSENTRY32W pe = new Native.PROCESSENTRY32W();
                pe.dwSize = (uint)Marshal.SizeOf(typeof(Native.PROCESSENTRY32W));
                if (Native.Process32FirstW(snap, ref pe))
                {
                    do
                    {
                        string name = pe.szExeFile ?? "";
                        if (pe.th32ProcessID <= 4) continue;
                        if (!IsCandidateName(name)) continue;

                        ulong mBase;
                        uint mSize;
                        bool hasUe;
                        bool modOk = InspectModules(pe.th32ProcessID, out mBase, out mSize, out hasUe);

                        int prio = 0;
                        if (hasUe) prio += 1000;
                        if (name.Equals("HassleOnline-Win64-Shipping.exe", StringComparison.OrdinalIgnoreCase)) prio += 500;
                        else if (name.IndexOf("Win64-Shipping.exe", StringComparison.OrdinalIgnoreCase) >= 0) prio += 300;
                        else if (name.Equals("HassleOnline.exe", StringComparison.OrdinalIgnoreCase)) prio += 50;
                        else prio += 10;

                        // Larger executable image = real UE5 game binary, not a small bootstrapper/launcher
                        if (modOk && mSize >= 20U * 1024U * 1024U) prio += 200;

                        cands.Add(new ProcCandidate
                        {
                            Pid = pe.th32ProcessID,
                            Name = name,
                            HasUe4ss = hasUe,
                            MainBase = mBase,
                            MainSize = mSize,
                            Priority = prio,
                        });
                    } while (Native.Process32NextW(snap, ref pe));
                }
            }
            finally
            {
                Native.CloseHandle(snap);
            }

            if (cands.Count == 0) return false;

            cands.Sort((a, b) =>
            {
                int cmp = b.Priority.CompareTo(a.Priority);
                if (cmp != 0) return cmp;
                return b.MainSize.CompareTo(a.MainSize);
            });

            uint access = Native.PROCESS_VM_READ | Native.PROCESS_VM_WRITE |
                          Native.PROCESS_VM_OPERATION | Native.PROCESS_QUERY_INFORMATION;

            foreach (ProcCandidate c in cands)
            {
                IntPtr h = Native.OpenProcess(access, false, c.Pid);
                if (h == IntPtr.Zero)
                {
                    int err = Marshal.GetLastWin32Error();
                    if (err == 5) LastWin32Error = 5;
                    continue;
                }

                // If caller gave a known UObject address, verify this process actually maps it!
                if (IsValidUserAddr(probeAddr))
                {
                    Native.MEMORY_BASIC_INFORMATION mbi;
                    UIntPtr qret = Native.VirtualQueryEx(
                        h, new UIntPtr(probeAddr), out mbi,
                        new UIntPtr((uint)Marshal.SizeOf(typeof(Native.MEMORY_BASIC_INFORMATION))));
                    if (qret == UIntPtr.Zero || mbi.State != Native.MEM_COMMIT)
                    {
                        Native.CloseHandle(h);
                        continue;
                    }
                }

                Pid = c.Pid;
                Handle = h;
                ExeName = c.Name;
                HasUe4ss = c.HasUe4ss;
                MainBase = c.MainBase;
                MainSize = c.MainSize;

                if (MainBase == 0 || MainSize == 0)
                {
                    ulong mb;
                    uint ms;
                    bool hu;
                    if (InspectModules(Pid, out mb, out ms, out hu))
                    {
                        MainBase = mb;
                        MainSize = ms;
                        HasUe4ss = hu;
                    }
                }
                if (MainBase == 0 || MainSize == 0)
                {
                    ResolveMainModuleByHandle();
                }

                ReadPeTimestamp();
                LastWin32Error = 0;
                return true;
            }

            return false;
        }

        public bool ResolveMainModuleByHandle()
        {
            if (Handle == IntPtr.Zero) return false;
            try
            {
                IntPtr[] mods = new IntPtr[4];
                uint needed;
                if (Native.K32EnumProcessModulesEx(Handle, mods, (uint)(mods.Length * IntPtr.Size), out needed, 0x03) && needed >= (uint)IntPtr.Size && mods[0] != IntPtr.Zero)
                {
                    Native.MODULEINFO mi;
                    if (Native.K32GetModuleInformation(Handle, mods[0], out mi, (uint)Marshal.SizeOf(typeof(Native.MODULEINFO))))
                    {
                        MainBase = (ulong)mi.lpBaseOfDll.ToInt64();
                        MainSize = mi.SizeOfImage;
                        return MainBase != 0 && MainSize > 0;
                    }
                }
            }
            catch { }
            return false;
        }

        private void ReadPeTimestamp()
        {
            PeTimestamp = 0;
            if (MainBase == 0) return;
            byte[] dos = ReadExact(MainBase, 0x100);
            if (dos != null && dos.Length >= 0x40 && dos[0] == 'M' && dos[1] == 'Z')
            {
                int peOff = BitConverter.ToInt32(dos, 0x3C);
                if (peOff > 0 && peOff < 0x1000)
                {
                    byte[] peHdr = ReadExact(MainBase + (ulong)peOff, 24);
                    if (peHdr != null && peHdr.Length >= 12 && peHdr[0] == 'P' && peHdr[1] == 'E')
                    {
                        PeTimestamp = BitConverter.ToUInt32(peHdr, 8);
                    }
                }
            }
        }

        public bool QueryRegion(ulong addr, out ulong regionEnd, out bool readable, out bool writable)
        {
            regionEnd = 0;
            readable = false;
            writable = false;
            LastQueryDiag = "";
            if (!IsAlive || !IsValidUserAddr(addr))
            {
                LastQueryDiag = "invalid_handle_or_addr";
                return false;
            }

            Native.MEMORY_BASIC_INFORMATION mbi;
            UIntPtr ret = Native.VirtualQueryEx(
                Handle,
                new UIntPtr(addr),
                out mbi,
                new UIntPtr((uint)Marshal.SizeOf(typeof(Native.MEMORY_BASIC_INFORMATION)))
            );
            if (ret == UIntPtr.Zero)
            {
                LastWin32Error = Marshal.GetLastWin32Error();
                LastQueryDiag = "VQ_err=" + LastWin32Error;
                return false;
            }
            if (mbi.State != Native.MEM_COMMIT)
            {
                LastQueryDiag = string.Format("State=0x{0:X}", mbi.State);
                return false;
            }
            if ((mbi.Protect & Native.PAGE_GUARD) != 0 || (mbi.Protect & Native.PAGE_NOACCESS) != 0)
            {
                LastQueryDiag = string.Format("Protect=0x{0:X}", mbi.Protect);
                return false;
            }

            uint p = mbi.Protect & 0xFF;
            readable = (p == Native.PAGE_READONLY || p == Native.PAGE_READWRITE ||
                        p == Native.PAGE_WRITECOPY || p == Native.PAGE_EXECUTE_READ ||
                        p == Native.PAGE_EXECUTE_READWRITE || p == Native.PAGE_EXECUTE_WRITECOPY);
            writable = (p == Native.PAGE_READWRITE || p == Native.PAGE_EXECUTE_READWRITE);
            regionEnd = mbi.BaseAddress.ToUInt64() + mbi.RegionSize.ToUInt64();
            LastQueryDiag = string.Format("OK State=0x{0:X} Prot=0x{1:X} Avail=0x{2:X}", mbi.State, mbi.Protect, regionEnd - addr);
            return readable;
        }

        public byte[] ReadChunkBounded(ulong addr, int maxBytes)
        {
            ulong regionEnd;
            bool readable, writable;
            if (!QueryRegion(addr, out regionEnd, out readable, out writable) || !readable) return null;
            ulong avail = regionEnd > addr ? (regionEnd - addr) : 0;
            int toRead = (int)Math.Min((ulong)maxBytes, avail);
            if (toRead <= 0) return null;
            byte[] buf = ReadExact(addr, toRead);
            if (buf == null)
            {
                LastQueryDiag = "RPM_err=" + LastWin32Error + " (" + LastQueryDiag + ")";
            }
            return buf;
        }

        public byte[] ReadExact(ulong addr, int size)
        {
            if (size <= 0 || !IsAlive || !IsValidUserAddr(addr)) return null;
            byte[] buf = new byte[size];
            UIntPtr nRead;
            if (!Native.ReadProcessMemory(Handle, new UIntPtr(addr), buf, new UIntPtr((uint)size), out nRead))
            {
                LastWin32Error = Marshal.GetLastWin32Error();
                return null;
            }
            if (nRead.ToUInt64() != (ulong)size)
            {
                LastWin32Error = 299;
                return null;
            }
            return buf;
        }

        public bool WriteExact(ulong addr, byte[] data)
        {
            if (data == null || data.Length == 0 || !IsAlive || !IsValidUserAddr(addr)) return false;
            ulong regionEnd;
            bool readable, writable;
            if (!QueryRegion(addr, out regionEnd, out readable, out writable) || !writable) return false;
            if (addr + (ulong)data.Length > regionEnd) return false;
            UIntPtr written;
            bool ok = Native.WriteProcessMemory(Handle, new UIntPtr(addr), data, new UIntPtr((uint)data.Length), out written)
                      && written.ToUInt64() == (ulong)data.Length;
            if (!ok) LastWin32Error = Marshal.GetLastWin32Error();
            return ok;
        }

        public void Dispose()
        {
            if (Handle != IntPtr.Zero)
            {
                Native.CloseHandle(Handle);
                Handle = IntPtr.Zero;
            }
            Pid = 0;
            MainBase = 0;
            MainSize = 0;
            PeTimestamp = 0;
            HasUe4ss = false;
        }
    }

    internal enum ValKind
    {
        F32 = 0,
        F64 = 1,
        I32 = 2,
    }

    internal sealed class NumCandidate
    {
        public string RootName;
        public int PtrOffset;
        public int Offset;
        public ValKind Kind;
        public double InitialValue;
        public double LastValue;
        public double TargetMax;
        public int Hits;

        public string KindStr
        {
            get
            {
                if (Kind == ValKind.F64) return "f64";
                if (Kind == ValKind.I32) return "i32";
                return "f32";
            }
        }

        public string Key
        {
            get
            {
                if (PtrOffset >= 0)
                    return string.Format("{0}+0x{1:X}->+0x{2:X}:{3}", RootName, PtrOffset, Offset, KindStr);
                return string.Format("{0}+0x{1:X}:{2}", RootName, Offset, KindStr);
            }
        }
    }

    internal sealed class FlagCandidate
    {
        public string RootName;
        public int PtrOffset;
        public int Offset;
        public byte InitialValue;
        public byte LastValue;

        public string Key
        {
            get
            {
                if (PtrOffset >= 0)
                    return string.Format("{0}+0x{1:X}->+0x{2:X}:u8", RootName, PtrOffset, Offset);
                return string.Format("{0}+0x{1:X}:u8", RootName, Offset);
            }
        }
    }

    internal static class Program
    {
        private static readonly UTF8Encoding Utf8NoBom = new UTF8Encoding(false);

        // Verified build config (measured on live HassleOnline-Win64-Shipping.exe, SizeOfImage = 0xB21D000)
        private const uint VERIFIED_BUILD_SIZE = 0xB21D000U;
        private const int VERIFIED_VEH_HP_OFFSET = 0x55C; // Vehicle + 0x55C (float32, 0..1000)

        private static string ModDir;
        private static string CmdPath;
        private static string ResPath;
        private static string AlivePath;
        private static string OffsetsPath;
        private static string ScanReportPath;
        private static string LogPath;
        private static bool UserResetOffsets = false;

        private static readonly List<NumCandidate> NumCands = new List<NumCandidate>();
        private static readonly List<FlagCandidate> FlagCands = new List<FlagCandidate>();
        private static ulong ScanVehAddr = 0;
        private static ulong ScanDmgAddr = 0;
        private static int ScanStep = 0;

        private static readonly List<NumCandidate> VerifiedHpOffsets = new List<NumCandidate>();
        private static readonly List<FlagCandidate> VerifiedFlagOffsets = new List<FlagCandidate>();

        private static void Log(string msg)
        {
            string line = "[" + DateTime.Now.ToString("HH:mm:ss") + "] " + msg;
            try { Console.WriteLine(line); } catch { }
            try
            {
                if (!string.IsNullOrEmpty(LogPath))
                {
                    if (File.Exists(LogPath) && new FileInfo(LogPath).Length > 65536)
                        File.WriteAllText(LogPath, line + "\r\n", Utf8NoBom);
                    else
                        File.AppendAllText(LogPath, line + "\r\n", Utf8NoBom);
                }
            }
            catch { }
        }

        [STAThread]
        private static string ComputeHwid()
        {
            string mg = "";
            try
            {
                using (RegistryKey k = RegistryKey.OpenBaseKey(RegistryHive.LocalMachine, RegistryView.Registry64).OpenSubKey("SOFTWARE\\Microsoft\\Cryptography"))
                {
                    if (k != null) { object v = k.GetValue("MachineGuid"); if (v != null) mg = v.ToString(); }
                }
            }
            catch { }
            uint serial = 0;
            try
            {
                string win = Environment.GetEnvironmentVariable("SystemRoot");
                if (string.IsNullOrEmpty(win)) win = Environment.GetFolderPath(Environment.SpecialFolder.Windows);
                string root = Path.GetPathRoot(win);
                uint a, b, c;
                Native.GetVolumeInformationW(root, null, 0, out serial, out a, out b, null, 0);
            }
            catch { }
            string seed = mg + "|" + serial.ToString("X8");
            using (SHA256 sha = SHA256.Create())
            {
                byte[] h = sha.ComputeHash(Encoding.ASCII.GetBytes(seed));
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < 8; i++) sb.Append(h[i].ToString("x2"));
                string up = sb.ToString().ToUpperInvariant();
                return up.Substring(0, 4) + "-" + up.Substring(4, 4) + "-" + up.Substring(8, 4) + "-" + up.Substring(12, 4);
            }
        }

        public static int Main(string[] args)
        {
            try { Console.OutputEncoding = Utf8NoBom; } catch { }
            try
            {
                bool createdNew;
                using (Mutex singleInst = new Mutex(true, "Local\\TsukiyomiVehRepairHelper_v9", out createdNew))
                {
                    if (!createdNew)
                    {
                        Log("Helper is already running in another window.");
                        return 2;
                    }

                    if (args.Length > 0 && Directory.Exists(args[0]))
                        ModDir = args[0];
                    else
                        ModDir = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, ".."));

                    CmdPath = Path.Combine(ModDir, "veh_cmd.txt");
                    ResPath = Path.Combine(ModDir, "veh_res.txt");
                    AlivePath = Path.Combine(ModDir, "veh_helper.alive");
                    OffsetsPath = Path.Combine(ModDir, "veh_offsets.cfg");
                    ScanReportPath = Path.Combine(ModDir, "veh_scan_result.txt");
                    LogPath = Path.Combine(Path.Combine(ModDir, "Tools"), "veh_helper.log");

                    // Clear stale command/result files from before launch so a leftover QUIT can never kill us
                    try { if (File.Exists(CmdPath)) File.Delete(CmdPath); } catch { }
                    try { if (File.Exists(ResPath)) File.Delete(ResPath); } catch { }

                    Log("Ready (v9). ModDir = " + ModDir);
                    try { File.WriteAllText(Path.Combine(ModDir, "veh_helper.hwid"), ComputeHwid(), Utf8NoBom); } catch { }
                    Log("Searching for HassleOnline game process (with UE4SS.dll)...");
                    RunLoop();
                    try { if (File.Exists(AlivePath)) File.Delete(AlivePath); } catch { }
                }
                return 0;
            }
            catch (Exception ex)
            {
                Log("FATAL ERROR: " + ex.ToString());
                return 1;
            }
        }

        private static void RunLoop()
        {
            using (TargetProcess proc = new TargetProcess())
            {
                DateTime lastAlive = DateTime.MinValue;
                DateTime lastAttachTry = DateTime.MinValue;
                bool everAttached = false;
                DateTime startedAt = DateTime.UtcNow;

                while (true)
                {
                    if (!proc.IsAlive)
                    {
                        if (everAttached) break;
                        if ((DateTime.UtcNow - startedAt).TotalMinutes > 10.0) break;
                        if ((DateTime.UtcNow - lastAttachTry).TotalMilliseconds >= 1000)
                        {
                            lastAttachTry = DateTime.UtcNow;
                            if (proc.Attach(0))
                            {
                                everAttached = true;
                                LoadOffsetsConfig(proc);
                                Log(string.Format(CultureInfo.InvariantCulture,
                                    "ATTACHED: {0} (PID={1}, UE4SS={2}, Size=0x{3:X}, Offsets={4})",
                                    proc.ExeName, proc.Pid, proc.HasUe4ss ? "YES" : "no", proc.MainSize, VerifiedHpOffsets.Count));
                                if (VerifiedHpOffsets.Count == 0)
                                    Log("In game: HOME -> Transport -> Step 1 -> bump wall -> Step 2.");
                            }
                            else if (proc.LastWin32Error == 5)
                            {
                                Log("ACCESS DENIED (error 5): Run StartVehHelper.bat as Administrator!");
                                Thread.Sleep(3000);
                            }
                        }
                    }

                    if ((DateTime.UtcNow - lastAlive).TotalMilliseconds >= 900)
                    {
                        lastAlive = DateTime.UtcNow;
                        WriteHeartbeat(proc);
                    }

                    if (File.Exists(CmdPath))
                    {
                        string cmdLine = null;
                        try
                        {
                            cmdLine = File.ReadAllText(CmdPath, Utf8NoBom).Trim();
                            File.Delete(CmdPath);
                        }
                        catch
                        {
                            cmdLine = null;
                        }

                        if (!string.IsNullOrEmpty(cmdLine))
                        {
                            Log("CMD -> " + cmdLine);
                            string res = HandleCommand(proc, cmdLine);
                            Log("RES <- " + res);
                            WriteAtomic(ResPath, res);
                            WriteHeartbeat(proc);
                        }
                    }

                    Thread.Sleep(15);
                }
            }
        }

        private static void WriteAtomic(string path, string content)
        {
            try
            {
                string tmp = path + ".tmp";
                File.WriteAllText(tmp, content, Utf8NoBom);
                if (File.Exists(path)) File.Delete(path);
                File.Move(tmp, path);
            }
            catch
            {
                try { File.WriteAllText(path, content, Utf8NoBom); } catch { }
            }
        }

        private static void WriteHeartbeat(TargetProcess proc)
        {
            long unix = (long)(DateTime.UtcNow - new DateTime(1970, 1, 1)).TotalSeconds;
            string status = proc.IsAlive ? "ATTACHED" : (proc.LastWin32Error == 5 ? "ACCESS_DENIED" : "WAITING");
            string offInfo = VerifiedHpOffsets.Count > 0
                ? VerifiedHpOffsets[0].Key
                : string.Format(CultureInfo.InvariantCulture, "SIZE:0x{0:X}", proc.MainSize);
            string line = string.Format(CultureInfo.InvariantCulture,
                "{0}|{1}|{2}|{3}|{4}|{5}|v7",
                unix, status, proc.Pid, VerifiedHpOffsets.Count, ScanStep, offInfo);
            WriteAtomic(AlivePath, line);
        }

        private static ulong ParseHex(string s)
        {
            if (string.IsNullOrEmpty(s)) return 0;
            s = s.Trim();
            if (s.StartsWith("0x", StringComparison.OrdinalIgnoreCase)) s = s.Substring(2);
            ulong v;
            return ulong.TryParse(s, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out v) ? v : 0;
        }

        private static ulong ResolveRootAddr(string rootName, ulong vehAddr, ulong dmgAddr)
        {
            if (rootName == "DamageComponent") return dmgAddr;
            if (rootName == "Vehicle") return vehAddr;
            return 0;
        }

        private static ulong ResolveFieldAddr(TargetProcess proc, string rootName, int ptrOffset, int offset, ulong vehAddr, ulong dmgAddr)
        {
            ulong root = ResolveRootAddr(rootName, vehAddr, dmgAddr);
            if (!TargetProcess.IsValidUserAddr(root)) return 0;
            if (ptrOffset >= 0)
            {
                byte[] pbuf = proc.ReadExact(root + (ulong)ptrOffset, 8);
                if (pbuf == null) return 0;
                ulong sub = BitConverter.ToUInt64(pbuf, 0);
                if (!TargetProcess.IsValidUserAddr(sub)) return 0;
                return sub + (ulong)offset;
            }
            return root + (ulong)offset;
        }

        private static double InferTargetMax(double initVal)
        {
            if (initVal <= 1.05) return 1.0;
            if (initVal <= 105.0) return 100.0;
            return 1000.0;
        }

        private static ValKind ParseKind(string s)
        {
            if (s == "f64") return ValKind.F64;
            if (s == "i32") return ValKind.I32;
            return ValKind.F32;
        }

        private static void LoadOffsetsConfig(TargetProcess proc)
        {
            VerifiedHpOffsets.Clear();
            VerifiedFlagOffsets.Clear();
            if (!proc.IsAlive) return;
            if (!File.Exists(OffsetsPath))
            {
                // Vehicle+0x55C — это оффсет ВНУТРИ структуры машины, не абсолютный адрес.
                // Он не должен гейтиться размером всего модуля: при патче игры SizeOfImage
                // меняется, а раскладка структуры машины обычно нет. Поэтому сеем всегда;
                // от неверного оффсета защищает runtime-проверка правдоподобности при REPAIR.
                VerifiedHpOffsets.Add(new NumCandidate
                {
                    RootName = "Vehicle",
                    PtrOffset = -1,
                    Offset = VERIFIED_VEH_HP_OFFSET,
                    Kind = ValKind.F32,
                    TargetMax = 1000.0,
                });
                SaveOffsetsConfig(proc);
                Log(string.Format(CultureInfo.InvariantCulture,
                    "Seeded built-in offset Vehicle+0x{0:X}:f32 (build Size=0x{1:X}, verified=0x{2:X})",
                    VERIFIED_VEH_HP_OFFSET, proc.MainSize, VERIFIED_BUILD_SIZE));
                return;
            }

            try
            {
                string[] lines = File.ReadAllLines(OffsetsPath, Utf8NoBom);
                uint cfgSize = 0, cfgTs = 0;
                List<NumCandidate> tmpHp = new List<NumCandidate>();
                List<FlagCandidate> tmpFl = new List<FlagCandidate>();

                foreach (string raw in lines)
                {
                    string line = raw.Trim();
                    if (line.Length == 0 || line.StartsWith("#")) continue;
                    string[] kv = line.Split(new[] { '=' }, 2);
                    if (kv.Length != 2) continue;
                    string k = kv[0].Trim();
                    string v = kv[1].Trim();

                    if (k == "module_size") uint.TryParse(v, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out cfgSize);
                    else if (k == "pe_timestamp") uint.TryParse(v, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out cfgTs);
                    else if (k == "hp")
                    {
                        string[] p = v.Split('|');
                        if (p.Length >= 4)
                        {
                            int ptrOff = p[1] == "-1" ? -1 : Convert.ToInt32(p[1], 16);
                            int off = Convert.ToInt32(p[2], 16);
                            double tmax = 1000.0;
                            if (p.Length >= 5) double.TryParse(p[4], NumberStyles.Float, CultureInfo.InvariantCulture, out tmax);
                            tmpHp.Add(new NumCandidate
                            {
                                RootName = p[0],
                                PtrOffset = ptrOff,
                                Offset = off,
                                Kind = ParseKind(p[3]),
                                TargetMax = tmax > 0.1 ? tmax : 1000.0,
                            });
                        }
                    }
                    else if (k == "flag")
                    {
                        string[] p = v.Split('|');
                        if (p.Length == 3)
                        {
                            int ptrOff = p[1] == "-1" ? -1 : Convert.ToInt32(p[1], 16);
                            int off = Convert.ToInt32(p[2], 16);
                            tmpFl.Add(new FlagCandidate
                            {
                                RootName = p[0],
                                PtrOffset = ptrOff,
                                Offset = off,
                            });
                        }
                    }
                }

                if (cfgSize == proc.MainSize && cfgTs == proc.PeTimestamp)
                {
                    VerifiedHpOffsets.AddRange(tmpHp);
                    VerifiedFlagOffsets.AddRange(tmpFl);
                }
            }
            catch { }

            if (VerifiedHpOffsets.Count == 0)
            {
                VerifiedHpOffsets.Add(new NumCandidate
                {
                    RootName = "Vehicle",
                    PtrOffset = -1,
                    Offset = VERIFIED_VEH_HP_OFFSET,
                    Kind = ValKind.F32,
                    TargetMax = 1000.0,
                });
                Log(string.Format(CultureInfo.InvariantCulture,
                    "Seeded built-in offset Vehicle+0x{0:X}:f32 (build Size=0x{1:X}, verified=0x{2:X})",
                    VERIFIED_VEH_HP_OFFSET, proc.MainSize, VERIFIED_BUILD_SIZE));
            }
        }

        private static void SaveOffsetsConfig(TargetProcess proc)
        {
            if (!proc.IsAlive) return;
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("# Tsukiyomi verified vehicle memory offsets (auto-discovered)");
            sb.AppendFormat(CultureInfo.InvariantCulture, "module_name={0}\r\n", proc.ExeName);
            sb.AppendFormat(CultureInfo.InvariantCulture, "module_size={0:X}\r\n", proc.MainSize);
            sb.AppendFormat(CultureInfo.InvariantCulture, "pe_timestamp={0:X}\r\n", proc.PeTimestamp);
            foreach (NumCandidate c in VerifiedHpOffsets)
            {
                string ptrStr = c.PtrOffset < 0 ? "-1" : string.Format("{0:X}", c.PtrOffset);
                sb.AppendFormat(CultureInfo.InvariantCulture, "hp={0}|{1}|{2:X}|{3}|{4:F1}\r\n",
                    c.RootName, ptrStr, c.Offset, c.KindStr, c.TargetMax);
            }
            foreach (FlagCandidate f in VerifiedFlagOffsets)
            {
                string ptrStr = f.PtrOffset < 0 ? "-1" : string.Format("{0:X}", f.PtrOffset);
                sb.AppendFormat(CultureInfo.InvariantCulture, "flag={0}|{1}|{2:X}\r\n",
                    f.RootName, ptrStr, f.Offset);
            }
            WriteAtomic(OffsetsPath, sb.ToString());
        }

        private static int ScanRegionIntoCandidates(
            TargetProcess proc,
            string rootName,
            int ptrOffset,
            ulong baseAddr,
            int scanSize,
            int startOff,
            StringBuilder report)
        {
            byte[] data = proc.ReadChunkBounded(baseAddr, scanSize);
            if (data == null || data.Length <= startOff) return 0;

            if (report != null && ptrOffset < 0)
            {
                report.AppendFormat(CultureInfo.InvariantCulture,
                    "--- {0} @ 0x{1:X} (read {2} bytes) ---\r\n", rootName, baseAddr, data.Length);
            }

            // 1. 4-byte aligned floats (0.05 .. 10000.0)
            for (int off = startOff; off + 4 <= data.Length; off += 4)
            {
                float fv = BitConverter.ToSingle(data, off);
                if (!float.IsNaN(fv) && !float.IsInfinity(fv) && fv >= 0.05f && fv <= 10000.0f)
                {
                    NumCands.Add(new NumCandidate
                    {
                        RootName = rootName,
                        PtrOffset = ptrOffset,
                        Offset = off,
                        Kind = ValKind.F32,
                        InitialValue = fv,
                        LastValue = fv,
                        TargetMax = InferTargetMax(fv),
                    });
                    if (report != null && ptrOffset < 0 && rootName == "DamageComponent")
                    {
                        report.AppendFormat(CultureInfo.InvariantCulture,
                            "  +0x{0:X3} f32 = {1:F3}\r\n", off, fv);
                    }
                }

                // 2. 4-byte aligned int32 (1 .. 10000)
                int iv = BitConverter.ToInt32(data, off);
                if (iv >= 1 && iv <= 10000)
                {
                    NumCands.Add(new NumCandidate
                    {
                        RootName = rootName,
                        PtrOffset = ptrOffset,
                        Offset = off,
                        Kind = ValKind.I32,
                        InitialValue = iv,
                        LastValue = iv,
                        TargetMax = InferTargetMax(iv),
                    });
                }
            }

            // 3. 8-byte aligned doubles (0.05 .. 10000.0)
            for (int off = (startOff + 7) & ~7; off + 8 <= data.Length; off += 8)
            {
                double dv = BitConverter.ToDouble(data, off);
                if (!double.IsNaN(dv) && !double.IsInfinity(dv) && dv >= 0.05 && dv <= 10000.0)
                {
                    NumCands.Add(new NumCandidate
                    {
                        RootName = rootName,
                        PtrOffset = ptrOffset,
                        Offset = off,
                        Kind = ValKind.F64,
                        InitialValue = dv,
                        LastValue = dv,
                        TargetMax = InferTargetMax(dv),
                    });
                }
            }

            // 4. Bool-like bytes (0 or 1) inside DamageComponent
            if (rootName == "DamageComponent" && ptrOffset < 0)
            {
                int flagEnd = Math.Min(data.Length, 0x480);
                for (int off = startOff; off < flagEnd; off++)
                {
                    byte b = data[off];
                    if (b == 0 || b == 1)
                    {
                        FlagCands.Add(new FlagCandidate
                        {
                            RootName = rootName,
                            PtrOffset = -1,
                            Offset = off,
                            InitialValue = b,
                            LastValue = b,
                        });
                    }
                }
            }

            // 5. Follow 1-level heap pointers inside DamageComponent and Vehicle
            if (ptrOffset < 0)
            {
                HashSet<ulong> seenPtrs = new HashSet<ulong>();
                int pStart = (rootName == "DamageComponent") ? 0x90 : 0x280;
                int pEnd = Math.Min(data.Length - 8, (rootName == "DamageComponent") ? 0x400 : 0x1200);
                int maxPtrs = (rootName == "DamageComponent") ? 24 : 24;
                for (int pOff = pStart; pOff <= pEnd; pOff += 8)
                {
                    ulong ptr = BitConverter.ToUInt64(data, pOff);
                    if (ptr >= 0x100000000UL && TargetProcess.IsValidUserAddr(ptr) && (ptr & 0x7UL) == 0 && !seenPtrs.Contains(ptr))
                    {
                        ulong rEnd;
                        bool r, w;
                        if (proc.QueryRegion(ptr, out rEnd, out r, out w) && r && w)
                        {
                            seenPtrs.Add(ptr);
                            if (seenPtrs.Count <= maxPtrs)
                            {
                                ScanRegionIntoCandidates(proc, rootName, pOff, ptr, 0x300, 0x0, null);
                            }
                        }
                    }
                }
            }

            return data.Length;
        }

        private static bool EnsureProcessMapsAddress(TargetProcess proc, ulong probeAddr)
        {
            if (proc.IsAlive && TargetProcess.IsValidUserAddr(probeAddr))
            {
                ulong rEnd;
                bool r, w;
                if (proc.QueryRegion(probeAddr, out rEnd, out r, out w) && r)
                    return true;

                // Address is NOT mapped in current PID -> we probably attached to a launcher/wrong PID!
                Log(string.Format(CultureInfo.InvariantCulture,
                    "WARN: 0x{0:X} not readable in {1} (PID={2}, {3}). Searching for real UE4SS process...",
                    probeAddr, proc.ExeName, proc.Pid, proc.LastQueryDiag));
                if (proc.Attach(probeAddr))
                {
                    LoadOffsetsConfig(proc);
                    Log(string.Format(CultureInfo.InvariantCulture,
                        "RE-ATTACHED: {0} (PID={1}, UE4SS={2}, Size=0x{3:X})",
                        proc.ExeName, proc.Pid, proc.HasUe4ss ? "YES" : "no", proc.MainSize));
                    return true;
                }
                return false;
            }
            if (!proc.IsAlive)
                return proc.Attach(probeAddr);
            return true;
        }

        private static bool ReadNumValue(TargetProcess proc, ulong addr, ValKind kind, out double val)
        {
            val = 0.0;
            int sz = (kind == ValKind.F64) ? 8 : 4;
            byte[] raw = proc.ReadExact(addr, sz);
            if (raw == null) return false;
            if (kind == ValKind.F64) val = BitConverter.ToDouble(raw, 0);
            else if (kind == ValKind.I32) val = BitConverter.ToInt32(raw, 0);
            else val = BitConverter.ToSingle(raw, 0);
            return !double.IsNaN(val) && !double.IsInfinity(val);
        }

        private static string HandleCommand(TargetProcess proc, string line)
        {
            string[] tok = line.Split(new[] { ' ', '\t' }, StringSplitOptions.RemoveEmptyEntries);
            if (tok.Length == 0) return "ERR|EMPTY|Пустая команда";
            string cmd = tok[0].ToUpperInvariant();

            ulong probe = (tok.Length >= 2) ? ParseHex(tok[1]) : 0;
            if (!proc.IsAlive)
            {
                if (!proc.Attach(probe))
                {
                    if (proc.LastWin32Error == 5)
                        return "ERR|ACCESS_DENIED|Запусти StartVehHelper.bat от имени Администратора";
                    return "ERR|NOT_ATTACHED|Процесс HassleOnline не найден";
                }
                LoadOffsetsConfig(proc);
            }

            if (cmd == "SNAP1")
            {
                if (tok.Length < 3) return "ERR|ARGS|Нужны адреса Vehicle и DamageComponent";
                ulong vehAddr = ParseHex(tok[1]);
                ulong dmgAddr = ParseHex(tok[2]);
                if (!TargetProcess.IsValidUserAddr(vehAddr) && !TargetProcess.IsValidUserAddr(dmgAddr))
                    return "ERR|ADDR|Некорректные адреса машины";

                if (!EnsureProcessMapsAddress(proc, TargetProcess.IsValidUserAddr(vehAddr) ? vehAddr : dmgAddr))
                {
                    if (proc.LastWin32Error == 5)
                        return "ERR|ACCESS_DENIED|Нет доступа к памяти (запусти батник от Администратора)";
                    return string.Format(CultureInfo.InvariantCulture,
                        "ERR|READ_FAIL|Не прочитать память ({0} PID={1}: {2})",
                        proc.ExeName, proc.Pid, proc.LastQueryDiag);
                }

                NumCands.Clear();
                FlagCands.Clear();
                ScanVehAddr = vehAddr;
                ScanDmgAddr = dmgAddr;
                ScanStep = 1;

                StringBuilder rep = new StringBuilder();
                rep.AppendLine("=== TSUKIYOMI VEHICLE HP SCAN (STEP 1) ===");
                rep.AppendFormat(CultureInfo.InvariantCulture, "Proc={0} PID={1} UE4SS={2} Vehicle=0x{3:X} DamageComponent=0x{4:X}\r\n",
                    proc.ExeName, proc.Pid, proc.HasUe4ss, vehAddr, dmgAddr);

                int dmgBytes = 0, vehBytes = 0;
                if (TargetProcess.IsValidUserAddr(dmgAddr))
                    dmgBytes = ScanRegionIntoCandidates(proc, "DamageComponent", -1, dmgAddr, 0x1000, 0x60, rep);
                if (TargetProcess.IsValidUserAddr(vehAddr))
                    vehBytes = ScanRegionIntoCandidates(proc, "Vehicle", -1, vehAddr, 0x3000, 0x180, rep);

                Log(string.Format(CultureInfo.InvariantCulture,
                    "SNAP1 read: dmg={0}B, veh={1}B, cands={2}, flags={3} (proc={4} PID={5})",
                    dmgBytes, vehBytes, NumCands.Count, FlagCands.Count, proc.ExeName, proc.Pid));

                rep.AppendFormat(CultureInfo.InvariantCulture,
                    "Read bytes: DamageComponent={0}, Vehicle={1} | candidates={2}, flags={3}\r\n",
                    dmgBytes, vehBytes, NumCands.Count, FlagCands.Count);
                WriteAtomic(ScanReportPath, rep.ToString());

                if (dmgBytes == 0 && vehBytes == 0)
                {
                    return string.Format(CultureInfo.InvariantCulture,
                        "ERR|READ_ZERO|0 байт прочитано ({0} PID={1}, err={2}, {3})",
                        proc.ExeName, proc.Pid, proc.LastWin32Error, proc.LastQueryDiag);
                }

                return string.Format(CultureInfo.InvariantCulture,
                    "OK|SNAP1|Снимок 1: {0} полей. Стукни авто и жми Шаг 2", NumCands.Count);
            }

            if (cmd == "SNAP2")
            {
                if (tok.Length < 3) return "ERR|ARGS|Нужны адреса";
                ulong vehAddr = ParseHex(tok[1]);
                ulong dmgAddr = ParseHex(tok[2]);
                if (ScanStep < 1 || NumCands.Count == 0)
                    return "ERR|NO_SNAP1|Сначала нажми «1. Скан до удара»";
                if (vehAddr != ScanVehAddr || dmgAddr != ScanDmgAddr)
                    return "ERR|VEH_CHANGED|Ты сменил машину — начни с Шага 1";

                List<NumCandidate> survived = new List<NumCandidate>();
                foreach (NumCandidate c in NumCands)
                {
                    ulong fAddr = ResolveFieldAddr(proc, c.RootName, c.PtrOffset, c.Offset, vehAddr, dmgAddr);
                    if (fAddr == 0) continue;
                    double nv;
                    if (!ReadNumValue(proc, fAddr, c.Kind, out nv)) continue;

                    double drop = c.LastValue - nv;
                    double minDrop = (c.InitialValue <= 1.5) ? 0.005 : 0.25;
                    if (drop >= minDrop && drop <= 9999.0 && nv >= 0.0 && nv < c.LastValue)
                    {
                        c.LastValue = nv;
                        c.Hits++;
                        survived.Add(c);
                    }
                }

                List<FlagCandidate> flagChanged = new List<FlagCandidate>();
                foreach (FlagCandidate fl in FlagCands)
                {
                    ulong fAddr = ResolveFieldAddr(proc, fl.RootName, fl.PtrOffset, fl.Offset, vehAddr, dmgAddr);
                    if (fAddr == 0) continue;
                    byte[] raw = proc.ReadExact(fAddr, 1);
                    if (raw == null) continue;
                    if (fl.InitialValue == 0 && raw[0] == 1)
                    {
                        fl.LastValue = 1;
                        flagChanged.Add(fl);
                    }
                }

                NumCands.Clear();
                NumCands.AddRange(survived);
                ScanStep++;

                StringBuilder rep = new StringBuilder();
                rep.AppendFormat(CultureInfo.InvariantCulture, "=== TSUKIYOMI VEHICLE HP SCAN (STEP {0}) ===\r\n", ScanStep);
                rep.AppendFormat(CultureInfo.InvariantCulture, "Survived candidates: {0}\r\n", survived.Count);
                foreach (NumCandidate c in survived)
                {
                    rep.AppendFormat(CultureInfo.InvariantCulture, "  {0} : {1:F3} -> {2:F3} (max={3:F1}, hits={4})\r\n",
                        c.Key, c.InitialValue, c.LastValue, c.TargetMax, c.Hits);
                }
                rep.AppendFormat(CultureInfo.InvariantCulture, "Changed 0->1 flag bytes in DamageComponent: {0}\r\n", flagChanged.Count);
                foreach (FlagCandidate fl in flagChanged)
                {
                    rep.AppendFormat(CultureInfo.InvariantCulture, "  {0} : 0 -> 1\r\n", fl.Key);
                }
                WriteAtomic(ScanReportPath, rep.ToString());

                if (survived.Count == 0)
                    return "ERR|ZERO|0 совпадений (авто не получило урона? Повтори с Шага 1)";

                if (survived.Count <= 4)
                {
                    survived.Sort((a, b) =>
                    {
                        int ra = (a.RootName == "DamageComponent" ? 0 : 1);
                        int rb = (b.RootName == "DamageComponent" ? 0 : 1);
                        if (ra != rb) return ra.CompareTo(rb);
                        int ka = (int)a.Kind;
                        int kb = (int)b.Kind;
                        if (ka != kb) return ka.CompareTo(kb);
                        return a.Offset.CompareTo(b.Offset);
                    });

                    VerifiedHpOffsets.Clear();
                    VerifiedHpOffsets.AddRange(survived);
                    VerifiedFlagOffsets.Clear();
                    if (flagChanged.Count > 0 && flagChanged.Count <= 3)
                        VerifiedFlagOffsets.AddRange(flagChanged);
                    UserResetOffsets = false;

                    SaveOffsetsConfig(proc);

                    return string.Format(CultureInfo.InvariantCulture,
                        "OK|LOCKED|Найден HP ({0}): {1} ({2:F1}->{3:F1})! Жми R",
                        survived.Count, survived[0].Key, survived[0].InitialValue, survived[0].LastValue);
                }

                return string.Format(CultureInfo.InvariantCulture,
                    "OK|NARROW|Осталось {0} полей — стукни ещё раз и жми Шаг 2", survived.Count);
            }

            if (cmd == "RESET_SCAN")
            {
                NumCands.Clear();
                FlagCands.Clear();
                VerifiedHpOffsets.Clear();
                VerifiedFlagOffsets.Clear();
                ScanStep = 0;
                try { if (File.Exists(OffsetsPath)) File.Delete(OffsetsPath); } catch { }
                return "OK|RESET|Скан и сохранённые оффсеты сброшены";
            }

            if (cmd == "REPAIR")
            {
                if (tok.Length < 3) return "ERR|ARGS|Нужны адреса";
                ulong vehAddr = ParseHex(tok[1]);
                ulong dmgAddr = ParseHex(tok[2]);

                if (proc.MainSize == 0) proc.ResolveMainModuleByHandle();
                // Оффсет структуры, не абсолют: сеем всегда, не гейтим размером модуля.
                if (VerifiedHpOffsets.Count == 0)
                {
                    VerifiedHpOffsets.Add(new NumCandidate
                    {
                        RootName = "Vehicle",
                        PtrOffset = -1,
                        Offset = VERIFIED_VEH_HP_OFFSET,
                        Kind = ValKind.F32,
                        TargetMax = 1000.0,
                    });
                    SaveOffsetsConfig(proc);
                }
                if (VerifiedHpOffsets.Count == 0)
                    return "ERR|NO_OFFSET|Нет оффсета HP";

                EnsureProcessMapsAddress(proc, TargetProcess.IsValidUserAddr(vehAddr) ? vehAddr : dmgAddr);

                int wroteCount = 0;
                int skippedRange = 0;
                double firstOld = -1.0;
                double firstMax = 1000.0;
                double probedVal = double.NaN; // что реально лежит по первому адресу — для диагностики
                bool probedOk = false;

                foreach (NumCandidate c in VerifiedHpOffsets)
                {
                    ulong fAddr = ResolveFieldAddr(proc, c.RootName, c.PtrOffset, c.Offset, vehAddr, dmgAddr);
                    if (fAddr == 0) continue;

                    double curVal;
                    if (!ReadNumValue(proc, fAddr, c.Kind, out curVal)) continue;
                    if (!probedOk) { probedVal = curVal; probedOk = true; }

                    double limit = Math.Max(2000.0, c.TargetMax * 2.0);
                    if (curVal < -50.0 || curVal > limit || double.IsNaN(curVal) || double.IsInfinity(curVal))
                    {
                        skippedRange++;
                        continue;
                    }

                    if (firstOld < 0.0) { firstOld = curVal; firstMax = c.TargetMax; }
                    byte[] valBytes;
                    if (c.Kind == ValKind.F64) valBytes = BitConverter.GetBytes(c.TargetMax);
                    else if (c.Kind == ValKind.I32) valBytes = BitConverter.GetBytes((int)Math.Round(c.TargetMax));
                    else valBytes = BitConverter.GetBytes((float)c.TargetMax);

                    if (proc.WriteExact(fAddr, valBytes))
                        wroteCount++;
                }

                foreach (FlagCandidate fl in VerifiedFlagOffsets)
                {
                    ulong fAddr = ResolveFieldAddr(proc, fl.RootName, fl.PtrOffset, fl.Offset, vehAddr, dmgAddr);
                    if (fAddr == 0) continue;
                    byte[] curRaw = proc.ReadExact(fAddr, 1);
                    if (curRaw != null && curRaw[0] == 1)
                        proc.WriteExact(fAddr, new byte[] { 0 });
                }

                if (wroteCount == 0)
                {
                    if (skippedRange > 0 && probedOk)
                        return string.Format(CultureInfo.InvariantCulture,
                            "ERR|OFFSET_MOVED|HP@Vehicle+0x{0:X}={1:F1} вне [0..2000] — билд сместил оффсет, пришли это число",
                            VERIFIED_VEH_HP_OFFSET, probedVal);
                    return "ERR|WRITE_FAIL|Нет доступа к памяти (запусти хелпер от админа)";
                }

                return string.Format(CultureInfo.InvariantCulture,
                    "OK|REPAIR|HP: {0:F1} -> {1:F0} ({2} полей)", firstOld, firstMax, wroteCount);
            }

            if (cmd == "QUIT_OLD")
            {
                return "OK|IGNORED|v7 helper already running";
            }

            if (cmd == "QUIT")
            {
                try { if (File.Exists(AlivePath)) File.Delete(AlivePath); } catch { }
                Environment.Exit(0);
            }

            return "ERR|UNKNOWN|Неизвестная команда";
        }
    }
}
