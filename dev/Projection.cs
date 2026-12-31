using System;
using System.Windows.Forms;
using System.Drawing;
using System.IO;
using System.Text;
using System.Net.Sockets;
using System.Threading.Tasks;
using System.Reflection;
using Microsoft.Web.WebView2.Core;

// Only the embedded player surface is rendered. The game sends controls on a
// private loopback connection and receives length-prefixed JPEGs and JSON.
sealed class Projection : Form {
    const string Home = "https://casino-royale.example/";
    readonly TcpClient pipe = new TcpClient();
    readonly System.Windows.Forms.Timer frames = new System.Windows.Forms.Timer { Interval=40 };
    CoreWebView2Controller controller;
    CoreWebView2 web;
    NetworkStream stream;
    StreamReader commands;
    string pending, directory, number, level;
    string localPrint="",localText="",localAudio="";
    bool busy;
    [STAThread] static void Main(string[] args) {
        if(args.Length!=2 && args.Length!=4) return;
        Application.EnableVisualStyles();
        using(var form = new Projection()) {
            try {
                if(args.Length==4){
                    form.directory=args[2];
                    form.number=args[3];
                    if(!System.Text.RegularExpressions.Regex.IsMatch(form.number,@"^(0[1-9]|1[0-2])$")) return;
                }
                form.pipe.NoDelay=true;
                form.pipe.Connect("127.0.0.1",int.Parse(args[0]));
                form.stream=form.pipe.GetStream();
                form.commands=new StreamReader(form.stream, Encoding.UTF8);
                form.Send(Encoding.ASCII.GetBytes(args[1]));
                form.ClientSize=new Size(960,540);
                form.ShowInTaskbar=false;
                form.FormBorderStyle=FormBorderStyle.None;
                form.Opacity=0;
                form.StartPosition=FormStartPosition.Manual;
                form.Location=new Point(-20000,-20000);
                form.Shown+=(o,e)=>form.StartPlayer();
                Application.Run(form);
            } finally {
                form.frames.Stop();
                if(form.controller!=null) form.controller.Close();
                form.pipe.Close();
            }
        }
    }
    protected override bool ShowWithoutActivation { get {return true;} }
    async void StartPlayer() {
        ReadCommands();
        try {
            var data=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"Casino Royale","Cinema");
            // The game already handles explicit play, volume and mute for archive
            // prints. Keep this profile separate from the YouTube browser.
            var options = new CoreWebView2EnvironmentOptions();
            if(number!=null) {
                data=Path.Combine(data,"ArchivePlayer");
                options.AdditionalBrowserArguments="--autoplay-policy=no-user-gesture-required";
            }
            var env=await CoreWebView2Environment.CreateAsync(null,data,options);
            if(IsDisposed) return;
            controller=await env.CreateCoreWebView2ControllerAsync(Handle);
            controller.Bounds=ClientRectangle;
            controller.ShouldDetectMonitorScaleChanges=false;
            controller.RasterizationScale=1;
            controller.IsVisible=true;
            web=controller.CoreWebView2;
            web.IsMuted=true;
            web.Settings.AreHostObjectsAllowed=false;
            web.Settings.AreDefaultContextMenusEnabled=false;
            web.Settings.AreDevToolsEnabled=false;
            web.Settings.IsStatusBarEnabled=false;
            web.Settings.IsZoomControlEnabled=false;
            web.Settings.IsGeneralAutofillEnabled=false;
            web.Settings.IsPasswordAutosaveEnabled=false;
            web.NavigationStarting+=(o,e)=>{if(e.Uri!=Home) e.Cancel=true;};
            web.NewWindowRequested+=(o,e)=>e.Handled=true;
            web.DownloadStarting+=(o,e)=>e.Cancel=true;
            web.PermissionRequested+=(o,e)=>e.State=CoreWebView2PermissionState.Deny;
            web.ProcessFailed+=(o,e)=>Fail();
            if(number!=null && Directory.Exists(directory)){
                web.SetVirtualHostNameToFolderMapping("films.example",directory,CoreWebView2HostResourceAccessKind.Allow);
                foreach(var ext in new[]{".m4a",".mp3",".ogg",".opus",".wav",".flac"}){
                    if(!File.Exists(Path.Combine(directory,number+ext))) continue;
                    localAudio="https://films.example/"+number+ext;
                    break;
                }
                foreach(var ext in new[]{".mp4",".webm"}){
                    if(!File.Exists(Path.Combine(directory,number+ext))) continue;
                    localPrint="https://films.example/"+number+ext;
                    long length=new FileInfo(Path.Combine(directory,number+ext)).Length;
                    if(localAudio=="" && ext==".mp4" &&
                       ((number=="07" && length==317429790L) || (number=="10" && length==623616428L)) &&
                       File.Exists(Path.Combine(directory,number+".intro.ogg")))
                        localAudio="https://films.example/"+number+".intro.ogg";
                    if(File.Exists(Path.Combine(directory,number+".vtt"))) localText="https://films.example/"+number+".vtt";
                    break;
                }
            }
            web.AddWebResourceRequestedFilter(Home,CoreWebView2WebResourceContext.Document);
            web.WebResourceRequested+=(o,e)=>{
                if(e.Request.Uri==Home) {
                    var document=Assembly.GetExecutingAssembly().GetManifestResourceStream(number==null?"Cinema.html":"Archive.html");
                    if(number!=null){
                        string page;
                        using(var reader=new StreamReader(document))page=reader.ReadToEnd();
                        document=new MemoryStream(Encoding.UTF8.GetBytes(page.Replace("LOCAL_PRINT",localPrint).Replace("LOCAL_TEXT",localText).Replace("LOCAL_AUDIO",localAudio)));
                    }
                    e.Response=env.CreateWebResourceResponse(document,200,"OK","Content-Type: text/html; charset=utf-8\r\nReferrer-Policy: strict-origin-when-cross-origin\r\nCache-Control: no-store");
                }
            };
            web.WebMessageReceived+=(o,e)=>{
                if(e.Source==Home && e.WebMessageAsJson.Length<4096) Send(Encoding.UTF8.GetBytes(e.WebMessageAsJson));
            };
            web.NavigationCompleted+=(o,e)=>{
                if(!e.IsSuccess) {Fail();return;}
                if(pending!=null) Dispatch(pending);
                if(level!=null) Dispatch(level);
                frames.Start();
            };
            frames.Tick+=Frame;
            web.Navigate(Home);
        } catch(Exception) {Fail();}
    }
    void Fail() {
        if(!IsDisposed) {Send(Encoding.ASCII.GetBytes("{\"error\":-1}")); Close();}
    }
    void Dispatch(string line) {
        if(web==null) return;
        var fields=line.Split(' ');
        web.IsMuted=fields[line.StartsWith("S ")?4:1]=="0";
        web.PostWebMessageAsString(line);
    }
    async void ReadCommands() {
        try {
            for(;;) {
                var line=await commands.ReadLineAsync();
                if(line==null || line=="Q" || line.Length>128) break;
                if(line=="T" && number!=null && web!=null)web.PostWebMessageAsString("T");
                else if(line.StartsWith("S ")) {
                    pending=line;
                    level=null;
                    Dispatch(line);
                } else if(line.StartsWith("V ")) {
                    level=line;
                    Dispatch(line);
                } else if(web!=null && (line.StartsWith("C ") || line.StartsWith("M "))) {
                    var fields=line.Split(' ');
                    int x=int.Parse(fields[1]), y=int.Parse(fields[2]);
                    if(x<0 || y<0 || x>=960 || y>=540) continue;
                    string point="\"x\":"+x+",\"y\":"+y;
                    await web.CallDevToolsProtocolMethodAsync("Input.dispatchMouseEvent","{\"type\":\"mouseMoved\","+point+"}");
                    if(fields[0]=="C") {
                        foreach(var k in new[]{"mousePressed","mouseReleased"})
                            await web.CallDevToolsProtocolMethodAsync("Input.dispatchMouseEvent","{\"type\":\""+k+"\",\"button\":\"left\",\"clickCount\":1,"+point+"}");
                    }
                }
            }
        } catch(Exception) {}
        if(!IsDisposed) Close();
    }
    void Send(byte[] data) {
        if(IsDisposed) return;
        try {
            stream.Write(BitConverter.GetBytes(data.Length),0,4);
            stream.Write(data,0,data.Length);
        } catch(IOException) { Close(); }
    }
    async void Frame(object sender,EventArgs e) {
        if(busy) return;
        busy=true;
        try {
            using(var jpeg=new MemoryStream()) {
                await web.CapturePreviewAsync(CoreWebView2CapturePreviewImageFormat.Jpeg,jpeg);
                if(jpeg.Length>0) Send(jpeg.ToArray());
            }
        } catch(Exception) {Fail();}
        finally {busy=false;}
    }
}
