using System;
using System.IO;
using System.Reflection;
using System.Security.Cryptography;

class Update {
    const string Pack = "AlienSurvival.pck";
    const string Game = "AlienSurvival.exe";
    static string Hash(Stream f) {
        using (var h = SHA256.Create()) return BitConverter.ToString(h.ComputeHash(f)).Replace("-", "");
    }
    static string HashFile(string path) {
        using (var f = File.OpenRead(path)) return Hash(f);
    }
    static void Apply() {
        if (!File.Exists(Pack) || !File.Exists(Game))
            throw new Exception("Extract this updater into the folder containing AlienSurvival.exe and AlienSurvival.pck.");
        if (HashFile(Game) != "@ENGINE@") throw new Exception("Different engine version. Download the full Windows ZIP.");
        string current = HashFile(Pack);
        if (current == "@NEW@") { Console.WriteLine("Pass 30 is already installed."); return; }
        if (current != "@OLD@") throw new Exception("This update requires the original Pass 28 build. Download the full Windows ZIP instead.");
        string backup = Pack+".pass28.bak";
        if (File.Exists(backup)) throw new Exception("A backup already exists. Move it to a safe location first.");
        string tmp = Path.GetRandomFileName();
        Console.WriteLine("Creating Pass 30. Keep the game closed...");
        var assembly = Assembly.GetExecutingAssembly();
        try {
            using (var input = File.OpenRead(Pack))
            using (var recipe = new BinaryReader(assembly.GetManifestResourceStream("delta")))
            using (var output = new FileStream(tmp, FileMode.CreateNew, FileAccess.Write)) {
                byte[] buffer = new byte[65536];
                while (recipe.BaseStream.Position < recipe.BaseStream.Length) {
                    int from = recipe.ReadInt32(), left = recipe.ReadInt32();
                    Stream source = from < 0 ? recipe.BaseStream : input;
                    if (from >= 0) input.Position = from;
                    while (left > 0) {
                        int n = source.Read(buffer,0,Math.Min(buffer.Length,left));
                        if (n == 0) throw new EndOfStreamException();
                        output.Write(buffer,0,n);
                        left -= n;
                    }
                }
            }
            if (HashFile(tmp) != "@NEW@") throw new Exception("Verification failed. Download the full ZIP.");
            File.Replace(tmp, Pack, backup);
        } finally {
            if (File.Exists(tmp)) File.Delete(tmp);
        }
        Console.WriteLine("Pass 30 installed! Start AlienSurvival.exe. Previous pack saved as "+backup);
        try {
            if (File.Exists("README.txt") && HashFile("README.txt") == "@README@")
                using (var help = assembly.GetManifestResourceStream("help"))
                using (var dest = File.Create("README.txt")) help.CopyTo(dest);
        } catch (IOException) { Console.WriteLine("The readme could not be refreshed."); }
          catch (UnauthorizedAccessException) { Console.WriteLine("The readme could not be refreshed."); }
    }
    static int Main() {
        int status = 0;
        try {
            Directory.SetCurrentDirectory(AppDomain.CurrentDomain.BaseDirectory);
            Apply();
        } catch (Exception e) {
            Console.WriteLine("Update stopped. "+e.Message);
            status = 1;
        }
        if (!Console.IsInputRedirected && !Console.IsOutputRedirected) {
            Console.WriteLine("Press Enter to close.");
            Console.ReadLine();
        }
        return status;
    }
}
