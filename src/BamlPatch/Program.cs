using System;
using System.Collections.Generic;
using System.IO;
using System.Resources;
using System.Windows.Markup.Localizer;
using Mono.Cecil;

namespace VirtualDesktopChinese
{
    internal static class Program
    {
        private static readonly Dictionary<string,string> T = new Dictionary<string,string>(StringComparer.Ordinal)
        {
            ["Settings..."]="设置...", ["Launch Game..."]="启动游戏...", ["Disconnect"]="断开连接", ["Exit"]="退出",
            ["Accounts"]="账户", ["BINDINGS"]="按键绑定", ["OPTIONS"]="选项", ["ADVANCED"]="高级", ["MEDIA"]="媒体", ["ABOUT"]="关于",
            ["Preferred Codec"]="首选编码器", ["Graphics Card:"]="显卡：", ["Headset:"]="头显：", ["Codec:"]="编码器：", ["Latency:"]="延迟：",
            ["Audio Streaming"]="音频串流", ["Gamepad Emulation"]="手柄模拟", ["Allow remote connections"]="允许远程连接",
            ["Automatically adjust bitrate"]="自动调整码率", ["Start with Windows"]="随 Windows 启动", ["Start minimized in tray"]="启动后最小化到托盘",
            ["Use virtual audio driver"]="使用虚拟音频驱动", ["Check for updates..."]="检查更新...", ["Show logs"]="显示日志"
        };

        [STAThread]
        private static int Main(string[] args)
        {
            try
            {
                string root = AppDomain.CurrentDomain.BaseDirectory;
                string exe = Path.Combine(root, "VirtualDesktop.Streamer.exe");
                if (!File.Exists(exe)) { Console.WriteLine("未找到 VirtualDesktop.Streamer.exe，请将本程序放到 VD 根目录。"); return 2; }
                string bak = exe + ".bak";
                if (!File.Exists(bak)) File.Copy(exe, bak, false);

                var asm = AssemblyDefinition.ReadAssembly(exe, new ReaderParameters { ReadWrite = false, InMemory = true });
                int changed = 0;
                foreach (var resource in asm.MainModule.Resources)
                {
                    var er = resource as EmbeddedResource;
                    if (er == null || !er.Name.EndsWith(".resources", StringComparison.OrdinalIgnoreCase)) continue;
                    byte[] raw;
                    using (var s = er.GetResourceStream()) { using (var ms = new MemoryStream()) { s.CopyTo(ms); raw = ms.ToArray(); } }
                    var output = new MemoryStream(); bool modified = false;
                    using (var input = new MemoryStream(raw))
                    using (var reader = new ResourceReader(input))
                    using (var writer = new ResourceWriter(output))
                    {
                        var en = reader.GetEnumerator();
                        while (en.MoveNext())
                        {
                            string key = (string)en.Key;
                            object value = en.Value;
                            if (value is Stream && key.EndsWith(".baml", StringComparison.OrdinalIgnoreCase))
                            {
                                var bs = (Stream)value; var bytes = ReadAll(bs);
                                var localized = LocalizeBaml(bytes, ref changed);
                                writer.AddResource(key, localized); modified = true;
                            }
                            else writer.AddResource(key, value);
                        }
                        writer.Generate();
                    }
                    if (modified) er = new EmbeddedResource(er.Name, er.Attributes, output.ToArray());
                }
                asm.Write(exe + ".tmp"); asm.Dispose();
                File.Replace(exe + ".tmp", exe, exe + ".restore", true);
                Console.WriteLine("完成，修改项：" + changed + "。原文件备份：" + bak);
                return 0;
            }
            catch (Exception ex) { Console.WriteLine(ex); return 1; }
        }

        private static byte[] LocalizeBaml(byte[] bytes, ref int changed)
        {
            using (var input = new MemoryStream(bytes))
            {
                var localizer = new BamlLocalizer(input);
                var dict = localizer.ExtractResources();
                foreach (var pair in dict)
                {
                    string text = pair.Value.Content;
                    if (text != null && T.TryGetValue(text, out var cn)) { pair.Value.Content = cn; changed++; }
                }
                using (var output = new MemoryStream()) { localizer.UpdateBaml(output, dict); return output.ToArray(); }
            }
        }
        private static byte[] ReadAll(Stream s) { using (var m = new MemoryStream()) { s.CopyTo(m); return m.ToArray(); } }
    }
}
