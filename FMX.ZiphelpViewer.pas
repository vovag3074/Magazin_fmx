{*******************************************************}
{                                                       }
{            Ziphelp Viewer Template for FMX            }
{                Released September 2023                }
{                                                       }
{          Copyright(c) 2023 EC Software GmbH           }
{         http://www.helpandmanual.com/ziphelp/         }
{                                                       }
{*******************************************************}

unit FMX.ZiphelpViewer;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Actions,
{$IFDEF MSWINDOWS}
  Winapi.Windows, Winapi.ShellAPI,
{$ELSE}
  {$IFDEF MACOS}
    Posix.Stdlib,
  {$ELSE}
    iOS/Android/Linux implementation remains
  {$ENDIF}
{$ENDIF}
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Memo.Types, FMX.ScrollBox,
  FMX.Memo, FMX.StdCtrls, FMX.Controls.Presentation, FMX.Presentation.Messages, FMX.ActnList,
  FMX.WebBrowser;  //Generic Delphi TWebBrowser control

type
  TZiphelpViewer = class(TForm)
    pnlToolbar: TPanel;
    btnHome: TSpeedButton;
    btnHistoryBack: TSpeedButton;
    btnHistoryForward: TSpeedButton;
    HistoryUpdateTimer: TTimer;
    meDebug: TMemo;
    ZiphelpViewerActions: TActionList;
    actHome: TAction;
    actHistoryBack: TAction;
    actHistoryForward: TAction;
    btnDebug1: TSpeedButton;
    WebBrowser: TWebBrowser;
    btnDebug2: TSpeedButton;
    procedure WebBrowserShouldStartLoadWithRequest(Sender: TObject; const URL: string);
    procedure HistoryUpdateTimerTimer(Sender: TObject);
    procedure actNavigateExecute(Sender: TObject);
    procedure btnDebug1Click(Sender: TObject);
    procedure btnDebug2Click(Sender: TObject);
  private
    FDefaultPage: String;
    FOpenExternalInDefaultBrowser: Boolean;
  public
    constructor Create(AOwner: TComponent); override;
    procedure DebugMsg(Sender: TObject; AMessage: String);
    procedure LoadUrl(const AUrl: String);
    property  OpenExternalInDefaultBrowser: Boolean read FOpenExternalInDefaultBrowser write FOpenExternalInDefaultBrowser;
    property  DefaultPage: String read FDefaultPage write FDefaultPage; //This property is used by the "Home" button
  end;

var
  ZiphelpViewer: TZiphelpViewer;

implementation

{$R *.fmx}


constructor TZiphelpViewer.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
{$IFDEF DEBUG}
  meDebug.Lines.Clear;
{$ELSE}
  meDebug.Visible := false;
  btnDebug1.Visible := false;
  btnDebug2.Visible := false;
{$ENDIF}
  FOpenExternalInDefaultBrowser := false;
end;

procedure TZiphelpViewer.LoadUrl(const AUrl: String);
begin
  WebBrowser.Navigate(AUrl);
end;

procedure TZiphelpViewer.HistoryUpdateTimerTimer(Sender: TObject);
begin
  HistoryUpdateTimer.Enabled := false;
  actHistoryBack.Enabled := WebBrowser.CanGoBack;
  actHistoryForward.Enabled := WebBrowser.CanGoForward;
end;

procedure TZiphelpViewer.actNavigateExecute(Sender: TObject);
begin
  case TAction(Sender).Tag of
   0: WebBrowser.Navigate(FDefaultpage);
  -1: WebBrowser.GoBack;
   1: WebBrowser.GoForward;
  end;
  HistoryUpdateTimer.Enabled := true;
end;

procedure TZiphelpViewer.btnDebug1Click(Sender: TObject);
begin
{$IFDEF DEBUG}
  WebBrowser.EvaluateJavascript('alert(navigator.userAgent)');
{$ENDIF}
end;

procedure TZiphelpViewer.btnDebug2Click(Sender: TObject);
begin
{$IFDEF DEBUG}
  meDebug.Lines.Clear;
{$ENDIF}
end;

procedure TZiphelpViewer.WebBrowserShouldStartLoadWithRequest(Sender: TObject; const URL: string);
var
  IsExternalUrl: Boolean;
begin
{$IFDEF DEBUG}
  DebugMsg(Sender, 'ShouldStartLoadWithRequest: ' + url);
{$ENDIF}

  { $64 question: How do we know if a url is an "external" address?

    Answer: We don't know for sure. If we are viewing local HTML files, either zipped
            or uncompressed, we can compare the "files://" prefix against a "https://"
            prefix.

            But even a local Webhelp system might refer to external resources such
            as YouTube videos. If we consider this "external", the YouTube video
            embedded in the help page would not load. It'll open in the default
            browser. So we do not know for sure.

            You, as a developer, could implement your own "detection" code here.
            The following line just do a rudimentary check.  }

  IsExternalUrl := not WideSameText(copy(FDefaultPage, 1, 20), copy(URL, 1, 20));
  if WideSameText(URL, 'about:blank') then  //MSIE loves about:blank and loads it a lot...
    IsExternalUrl := false;

  { Display external links in default web browser }
  if FOpenExternalInDefaultBrowser and IsExternalUrl then
  begin
    WebBrowser.Stop;

  {$IFDEF MSWINDOWS}
    if (WebBrowser.WindowsActiveEngine = TWindowsActiveEngine.Edge) then
      ShellExecute(0, 'open', PChar(URL), nil, nil, SW_SHOWNORMAL);
    {Or else... it's using MSIE and ignores View.Stop.
     In VCL with have better control over TWebBrowser, but FMX is very limited here. }
  {$ELSE}
    {$IFDEF MACOS}
      _system(PAnsiChar('open ' + AnsiString(URL)));
    {$ELSE}
      iOS/Android/Linux implementation remains
    {$ENDIF}
  {$ENDIF}

  {$IFDEF ZIPHELP_DEBUG}
    DebugMsg(Sender, '--> open external');
  {$ENDIF}

    exit;
  end;
  HistoryUpdateTimer.Enabled := true;
end;

procedure TZiphelpViewer.DebugMsg(Sender: TObject; AMessage: String);
begin
{$IFDEF DEBUG}
  meDebug.Lines.Add(Sender.Classname + '.' + AMessage);
{$ENDIF}
end;

end.
