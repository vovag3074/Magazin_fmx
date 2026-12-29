unit frmMain;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.TMSFNCTypes, FMX.TMSFNCUtils,
  FMX.TMSFNCGraphics, FMX.TMSFNCGraphicsTypes, FMX.TMSFNCToolBar,
  System.IniFiles, FMX.TMSFNCCustomControl, FMX.TMSFNCCustomComponent,
  FMX.TMSFNCStyles, FMX.TMSFNCHint, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Phys, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys.FB,
  FireDAC.Phys.FBDef, FireDAC.FMXUI.Wait, FireDAC.Comp.Client, Data.DB,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Comp.DataSet, System.Generics.Collections,
{$IFDEF LINUX}
  FMUX.Api, FMUX.Config, Posix.Stdlib,
{$ENDIF}
{$IFDEF MSWindows}
  Winapi.DwmApi, FMX.Platform.Win, System.Notification,
{$ENDIF}
{$IFDEF MACOS}
  Macapi.Foundation, Macapi.Consts, Macapi.CocoaTypes, Macapi.CoreText,
  Macapi.AppKit, //You need it to create an '''NSApplication''' instance.
  Macapi.Helpers, //You need it to use the function StrToNSStr().
{$ENDIF}
  FMX.DialogService, FireDAC.Phys.IBBase, FMX.TMSFNCCustomScrollControl,
  FMX.TMSFNCTileList, FMX.Platform, FMX.ApplicationEvents, FMX.ListBox, FMX.Edit,
  CryptBase, AESObj, MiscObj, CryptoConst, FMX.Ani, System.Actions, FMX.ActnList,
  FireDAC.FMXUI.Async, FireDAC.Comp.UI, FMX.Styles, ZipHelp, FMX.ZiphelpViewer;

type
  TfmMain = class(TForm)
    sbMain: TStatusBar;
    stbMain: TStyleBook;
    tbMain: TTMSFNCToolBar;
    btMoveToSclad: TTMSFNCToolBarButton;
    TMSFNCToolBarButton2: TTMSFNCToolBarButton;
    TMSFNCToolBarSeparator1: TTMSFNCToolBarSeparator;
    btInvSclad: TTMSFNCToolBarButton;
    btAgent: TTMSFNCToolBarButton;
    pMain: TPanel;
    TMSFNCStylesManager1: TTMSFNCStylesManager;
    IBM: TFDManager;
    IBC: TFDConnection;
    IBT: TFDTransaction;
    IBT_Read: TFDTransaction;
    qUpdSclad: TFDCommand;
    qTestZal: TFDQuery;
    FBDriver: TFDPhysFBDriverLink;
    Lang1: TLang;
    myList: TTMSFNCTileList;
    TMSFNCToolBarSeparator2: TTMSFNCToolBarSeparator;
    btProd: TTMSFNCToolBarButton;
    TMSFNCToolBarSeparator3: TTMSFNCToolBarSeparator;
    btBank: TTMSFNCToolBarButton;
    qVal: TFDQuery;
    qTran: TFDQuery;
    ApplicationEvents1: TApplicationEvents;
    tmIdle: TTimer;
    TMSFNCToolBarSeparator4: TTMSFNCToolBarSeparator;
    btZak: TTMSFNCToolBarButton;
    myHint: TTMSFNCHint;
    mySave: TAESEncryption;
    lbStatus: TLabel;
    ActionList1: TActionList;
    acRetMain: TAction;
    acRefresh: TAction;
    FDGUIxAsyncExecuteDialog1: TFDGUIxAsyncExecuteDialog;
    FDGUIxWaitCursor1: TFDGUIxWaitCursor;
    procedure btMoveToScladClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btCloseClick(Sender: TObject);
    procedure btInvScladClick(Sender: TObject);
    procedure myListItemClick(Sender: TObject; AItemIndex: Integer);
    procedure btBankClick(Sender: TObject);
    procedure btProdClick(Sender: TObject);
    procedure ApplicationEvents1Exception(Sender: TObject; E: Exception);
    procedure IBCLost(Sender: TObject);
    procedure btAgentClick(Sender: TObject);
    procedure myListBeforeDrawItemBackground(Sender: TObject; AGraphics: TTMSFNCGraphics; ARect: TRectF; AItemIndex: Integer; var ADefaultDraw: Boolean);
    procedure ApplicationEvents1Idle(Sender: TObject; var Done: Boolean);
    procedure tmIdleTimer(Sender: TObject);
    procedure btZakClick(Sender: TObject);
    procedure acRetMainExecute(Sender: TObject);
    procedure acRefreshExecute(Sender: TObject);
  private
    { Private declarations }
    procedure LoadFormMoveToSclad;
    procedure LoadFormInv;
    procedure ShowBank;
    procedure BuildValList;
    procedure ShowProdaga;
    procedure DoSetup;
    procedure DoDBConnect;
  public
    { Public declarations }
    procedure StartMainTransaction;
    procedure StartReadTransaction;
    procedure StartAllTransaction;
    procedure EndMainTransaction;
    procedure EndReadTransaction;
    procedure EndAllTransaction;

    procedure UpdateSclad;
    procedure ClearOldFrame;
     /// <summary>
    /// Тест заказа на уже проданный или уже переданный
    /// </summary>
    /// <param name="NoZakaz">
    /// № заказа
    /// </param>
    /// <param name="isMove">
    /// 1 - уже переданный
    /// </param>
    /// <param name="isProd">
    /// 1 - уже проданный
    /// </param>
    /// <param name="NoAgn">
    /// № агента
    /// </param>
    /// <param name="NameAgn">
    /// Имя агента
    /// </param>
    function TestZakaz(NoZakaz: string; var isMove, isProd: Boolean; var NoAgn: Integer; var NameAgn: string): Integer;
    procedure ShowIBError(SError: string);
    function GetTranID: string;
    /// <summary>
    /// Выставляет указанную валюту как выбранную в выпадающем списке
    /// </summary>
    procedure GetValutFromComboBox(NoValut: Integer; var myBox: TComboBox);
    procedure onEditChangeTracking(Sender: TObject);
    procedure DinLoadStyle(StyleIndex: Integer);
    //--------------------------
    procedure ZiphelpShowHelp(Sender: TObject; AUrl: String);
  end;
procedure ShowInfo(T: string);

procedure ShowError(T: string);

function ShowQuestion(T: string): Boolean;

procedure ShowNotify(S: string);

function getStartProgrammDir: string;
/// <summary>
/// Вспомогательная процедура. Позволяет избавиться от ненужных для хранения
/// знаков разделения UIN
/// </summary>

procedure myCreateGUID(var P: string);

var
  fmMain: TfmMain;
  myINI: TIniFile;
  myStyleIndex:Integer;
  myHelp:TZiphelp;
  ZiphelpViewer:TZiphelpViewer;

  {$IFDEF MSWINDOWS}
  NtC: TNotificationCenter;
  Nt: TNotification;
 {$ENDIF}
   // словарь ключ = значение
  DistValut: TDictionary<integer, string>;

threadvar
  isLowConnect: Boolean;

const myStyleName:array of string =['GreenDark', 'Ubuntu','DarkBlue','DarkPearl','Gnome','DarkWin11','White11','Nero','Green','Gulf','Coral','Neon','UbuntuDarkClear','RegalBlueClear'];

implementation

uses
  frmInpSclad, frmInvScald, frmBank, frmProdaga, frmAgents, frmZakazy,
  frmSetupApp;

{$R *.fmx}

procedure TfmMain.ClearOldFrame;
begin
//  tbMain.Visible := true;
  if Assigned(fmInpMag) then
  begin
    fmInpMag.SaveINI;
    pMain.SetFocus;
    fmInpMag.Release;
    fmInpMag := nil;
  end
  else if Assigned(fmInv) then
  begin
    fmInv.SaveINI;
    pMain.SetFocus;
    fmInv.Release;
    fmInv := nil;
  end
  else if Assigned(fmBank) then
  begin
    fmBank.SaveINI;
    pMain.SetFocus;
    fmBank.Release;
    fmBank := nil;
  end
  else if Assigned(fmProd) then
  begin
    fmProd.SaveINI;
    pMain.SetFocus;
    fmProd.Release;
    fmProd := nil;
  end
  else if Assigned(fmAgn) then
  begin
    fmAgn.SaveINI;
    pMain.SetFocus;
    fmAgn.Release;
    fmAgn := nil;
  end
  else if Assigned(fmZak) then
  begin
    fmZak.SaveINI;
    pMain.SetFocus;
    fmZak.Release;
    fmZak := nil;
  end;
  myList.Visible := True;
end;

procedure TfmMain.DinLoadStyle(StyleIndex: Integer);
var FName:String;
begin
  {$IFDEF MSWINDOWS}
   FName:=myStyleName[StyleIndex]+'.Win.style';
  {$ENDIF}
  {$IFDEF LINUX}
   FName:=myStyleName[StyleIndex]+'.Lin.style';
  {$ENDIF}
  {$IFDEF MACOS}
   FName:=myStyleName[StyleIndex]+'.Mac.style';
  {$ENDIF}
  FName := getStartProgrammDir + 'Style' + PathDelim+FName;
  if FileExists(FName) then
  begin
    stbMain.UseStyleManager := False;
    stbMain.Styles.Clear;
    stbMain.LoadFromFile(FName);
    TStyleManager.SetStyleFromFile(FName);
    Application.ProcessMessages;
    stbMain.UseStyleManager := True;
  end;
end;

procedure TfmMain.DoDBConnect;
begin
  if fmMain.IBC.Connected then
  begin
    fmMain.IBC.Connected := False;
  end;
  lbStatus.Text := '';
  var S: string;
  S := myINI.ReadString('DBConnect', 'DataBaseName', '');
  if S.Trim = '' then
  begin
    ShowError('Неуказаны параметры соединения с Базой Данных. Зайдите в настройки и' + 'укажите параметры соединения...');
    Exit;
  end;
  fmMain.IBC.Params.Database := S;
  fmMain.IBC.Params.Values['Server'] := myINI.ReadString('DBConnect', 'ServerName', '');
  fmMain.IBC.Params.Username := myINI.ReadString('DBConnect', 'UserName', 'sysdba');
  var T: string;
  T := myINI.ReadString('DBConnect', 'Password', '');
  if T.Trim <> '' then
  begin
    mySave.inputFormat := TConvertType.raw;
    mySave.outputFormat := TConvertType.raw;
    mySave.key := 'Ihello3074Ihello';      //16 char
    mySave.keyLength := TAESKeyLength.kl128;
    mySave.inputFormat := TConvertType.hexa;
    T := mySave.Decrypt(T);
    fmMain.IBC.Params.Password := T;
  end;
  fmMain.IBC.Connected := True;
  lbStatus.Text := fmMain.IBC.Params.Values['Server'] + ':' + fmMain.IBC.Params.Database;
  fmMain.Caption := 'Рабочее место: ' + fmMain.IBC.Params.Database;
end;

procedure TfmMain.DoSetup;
begin
  fmSetup := TfmSetup.Create(fmMain);
  fmSetup.ShowModal;
  fmSetup.Free;
  fmSetup := nil;
end;

procedure TfmMain.EndAllTransaction;
begin
  EndMainTransaction;
  EndReadTransaction;
end;

procedure TfmMain.EndMainTransaction;
begin
  if fmMain.IBT.Active then
    fmMain.IBT.Commit;
end;

procedure TfmMain.EndReadTransaction;
begin
  if fmMain.IBT_Read.Active then
    fmMain.IBT_Read.Rollback;
end;

procedure TfmMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  ClearOldFrame;
  myINI.WriteInteger('Theme','ThemeIndex',myStyleIndex);
  Application.ProcessMessages;
  myINI.Free;
  DistValut.Free;
end;

procedure TfmMain.FormCreate(Sender: TObject);
begin
  myINI := TIniFile.Create(getStartProgrammDir + 'Bazar.ini');
  DoDBConnect;
  DistValut := TDictionary<integer, string>.Create;
  DistValut.Clear;
  BuildValList;
  isLowConnect := False;
  myStyleIndex := myINI.ReadInteger('Theme','ThemeIndex',0);
  DinLoadStyle(myStyleIndex);
  myHelp := TZiphelp.Create(Application);
  myHelp.OpenZipFile(getStartProgrammDir + 'ShoesMaster.zhelp');
  ZiphelpViewer := TZiphelpViewer.Create(nil);
  ZiphelpViewer.Caption:='Рабочее место продавца';
  myHelp.OnShowHelp := ZiphelpShowHelp;
  myHint.Font.Size:=12;
end;

function TfmMain.GetTranID: string;
begin
  StartReadTransaction;
  qTran.Active := True;
  Result := qTran.FieldByName('UUIN_CODE_128').AsString;
  qTran.Close;
  IBT_Read.Rollback;
end;

procedure TfmMain.GetValutFromComboBox(NoValut: Integer; var myBox: TComboBox);
var
  I: Integer;
  Item: TListBoxItem;
begin
  for I := 0 to myBox.Items.Count - 1 do
  begin
    Item := myBox.ListItems[I];
    if Item.Tag = NoValut then
    begin
      myBox.ItemIndex := I;
      Break;
    end;
  end;
end;

procedure TfmMain.IBCLost(Sender: TObject);
begin
 // Действия при потере соединения
  ShowNotify('Соединение потеряно! Попытка переподключения...');
  try
    IBC.Connected := False;
    Application.ProcessMessages;
    IBC.Connected := True;
    ShowNotify('Переподключение успешно.');
  except
    on E: Exception do
      ShowError('Ошибка переподключения: ' + E.Message);
  end;
end;

procedure TfmMain.LoadFormInv;
begin
  tbMain.Visible := False;
  myList.Visible := False;
  fmInv := TfmInv.Create(pMain);
  fmInv.Parent := pMain;
  fmInv.Align := TAlignLayout.Client;
  fmInv.tlMod.AdaptToStyle := True;
  fmInv.tlSize.AdaptToStyle := True;
  fmInv.tlZak.AdaptToStyle := True;
  fmInv.LoadINI;
  fmInv.ListMod;
end;

procedure TfmMain.LoadFormMoveToSclad;
begin
  tbMain.Visible := False;
  myList.Visible := False;
  fmInpMag := TfmInpMag.Create(pMain);
  fmInpMag.Parent := pMain;
  fmInpMag.Align := TAlignLayout.Client;
  fmInpMag.eTxt.SetFocus;
  fmInpMag.tlMove.AdaptToStyle := True;
  fmInpMag.LoadINI;
  fmInpMag.readSclad;
end;

procedure TfmMain.myListBeforeDrawItemBackground(Sender: TObject; AGraphics: TTMSFNCGraphics; ARect: TRectF; AItemIndex: Integer; var ADefaultDraw: Boolean);
begin
  case AItemIndex of
    0:
      AGraphics.Fill.Color := $44483D8B;
    1:
      AGraphics.Fill.Color := $448FBC8F;
    2:
      AGraphics.Fill.Color := $4400CED1;
    3:
      AGraphics.Fill.Color := $44FF1493;
    4:
      AGraphics.Fill.Color := $44D2691E;
    5:
      AGraphics.Fill.Color := $44ADFF2F;
    6:
      AGraphics.Fill.Color := $44B22222;
    7:
      AGraphics.Fill.Color := $44006400;
  end;
  ADefaultDraw := True;
end;

procedure TfmMain.myListItemClick(Sender: TObject; AItemIndex: Integer);
begin
  if AItemIndex = 0 then    //получение
  begin
    btMoveToSclad.OnClick(Sender);
  end;
  if AItemIndex = 4 then  // возврат
  begin

  end;
  if AItemIndex = 2 then  //склад
  begin
    btAgent.OnClick(Sender);
  end;
  if AItemIndex = 1 then  //склад
  begin
    btInvSclad.OnClick(Sender);
  end;
  if AItemIndex = 3 then  //банк
  begin
    btBank.OnClick(Sender);
  end;
  if AItemIndex = 5 then  //продажа
  begin
    btProd.OnClick(Sender);
  end;
  if AItemIndex = 6 then  //заказы
  begin
    btZak.OnClick(Sender);
  end;
  if AItemIndex = 7 then  //настройка
  begin
    DoSetup;
  end;
end;

procedure TfmMain.onEditChangeTracking(Sender: TObject);
var
  FEdit: TEdit;
  FFloat: Single;
begin
  if not (Sender is TEdit) then // Защитимся от не выспавшегося самого себя
    Exit;
  FEdit := (Sender as TEdit); // Для удобства...
  FEdit.Text := FEdit.Text.Replace(' ', ''); // Убираем случайные пробелы
  if (FEdit.Text.IsEmpty) or (FEdit.Text.Equals('-')) then // Если пусто (ничего не введено или все удалено) или только минус, ничего не делаем
    Exit;
  FEdit.Text := FEdit.Text.Replace('.', ','); // Заменяйм точку запятой
  FEdit.CaretPosition := FEdit.Text.Length + 2;
  if FEdit.Text.Equals(',') then // Если введен разделитель, добавляем перед ним ноль для красоты (не обязательно)
  begin
    FEdit.Text := '0,';
    FEdit.CaretPosition := FEdit.CaretPosition + 1; // без этого курсор останется между нулём и запятой
  end;
  if TryStrToFloat(FEdit.Text, FFloat) then // Пробуем преобразовать в число
    FEdit.TagString := FEdit.Text // Если удалось, сохраняем в временном хранилище
  else
    FEdit.Text := FEdit.TagString; // Если не удалось, восстанавливаем из временного хранилища
end;

procedure TfmMain.ShowBank;
begin
  tbMain.Visible := False;
  myList.Visible := False;
  fmBank := TfmBank.Create(pMain);
  fmBank.Parent := pMain;
  fmBank.Align := TAlignLayout.Client;
  fmBank.LoadINI;
end;

procedure TfmMain.ShowIBError(SError: string);
var
  My: tStringList;
  I, J: Integer;
  S: string;
begin
  try
    My := tStringList.Create;
    My.Clear;
    if Pos('exception', S) > 0 then
    begin
      My.Text := UTF8ToString(SError);
    end
    else
    begin
      My.Text := SError;
    end;
    for I := 0 to My.Count - 1 do
    begin
      S := My.Strings[I];
      if Pos('exception', S) > 0 then
      begin
        My.Delete(I);
        My.Delete(I);
        Break;
      end;
    end;
    S := My.Text;
    I := Length(S);
    J := Pos('At', S);
    if J > 0 then
      Delete(S, J, I - J);
    ShowNotify(S);
  finally
    My.Clear;
    FreeAndNil(My);
  end;
end;

procedure TfmMain.ShowProdaga;
begin
  tbMain.Visible := False;
  myList.Visible := False;
  fmProd := TfmProd.Create(pMain);
  fmProd.Parent := pMain;
  fmProd.Align := TAlignLayout.Client;
  fmProd.LoadINI;
end;

procedure TfmMain.StartAllTransaction;
begin
  fmMain.StartMainTransaction;
  fmMain.StartReadTransaction;
end;

procedure TfmMain.StartMainTransaction;
begin
  try
    if fmMain.IBT.Active then
    begin
      fmMain.IBT.Commit;
      Application.ProcessMessages;
    end;
    fmMain.IBT.StartTransaction;
  except
  end;
end;

procedure TfmMain.StartReadTransaction;
begin
  try
    if fmMain.IBT_Read.Active then
    begin
      fmMain.IBT_Read.Rollback;
      Application.ProcessMessages;
    end;
    fmMain.IBT_Read.StartTransaction;
  except
  end;
end;

function TfmMain.TestZakaz(NoZakaz: string; var isMove, isProd: Boolean; var NoAgn: Integer; var NameAgn: string): Integer;
begin
  Result := -1;
  isMove := false;
  isProd := false;
  NoAgn := -1;
  NameAgn := '';
  qTestZal.Close;
  qTestZal.Prepare;
  qTestZal.ParamByName('CZ').AsString := NoZakaz;
  qTestZal.Active := True;
  if not qTestZal.FieldByName('NO_AGN').IsNull then
  begin
    Result := qTestZal.FieldByName('NO_AGN').AsInteger;
    isMove := qTestZal.FieldByName('IS_MOVE').AsInteger = 1;
    isProd := qTestZal.FieldByName('IS_PROD').AsInteger = 1;
    NameAgn := qTestZal.FieldByName('AG_NAME').AsString + ' (' + qTestZal.FieldByName('ST_NAME').AsString + ')';
    NoAgn := qTestZal.FieldByName('NO_AGN').AsInteger;
  end;
  qTestZal.Close;
end;

procedure TfmMain.tmIdleTimer(Sender: TObject);
begin
  tmIdle.Enabled := False;
  IBC.Connected := False;
end;

procedure TfmMain.ApplicationEvents1Idle(Sender: TObject; var Done: Boolean);
begin
  tmIdle.Enabled := True;
  Done := True;
end;

procedure TfmMain.btAgentClick(Sender: TObject);
begin
  tbMain.Visible := False;
  myList.Visible := False;
  fmAgn := TfmAgn.Create(pMain);
  fmAgn.Parent := pMain;
  fmAgn.Align := TAlignLayout.Client;
  fmAgn.LoadINI;
end;

procedure TfmMain.btProdClick(Sender: TObject);
begin
  ShowProdaga;
end;

procedure TfmMain.btZakClick(Sender: TObject);
begin
  tbMain.Visible := False;
  myList.Visible := False;
  fmZak := TfmZak.Create(pMain);
  fmZak.Parent := pMain;
  fmZak.Align := TAlignLayout.Client;
  fmZak.LoadINI;
end;

procedure TfmMain.acRefreshExecute(Sender: TObject);
begin
  if Assigned(fmProd) then
  begin
    fmProd.RefreshList;
  end
  else if Assigned(fmBank) then
  begin
    fmBank.RefreshList;
  end;
end;

procedure TfmMain.acRetMainExecute(Sender: TObject);
begin
  ClearOldFrame;
end;

procedure TfmMain.ApplicationEvents1Exception(Sender: TObject; E: Exception);
begin
  try

  except
  end;
end;

procedure TfmMain.btBankClick(Sender: TObject);
begin
  ShowBank;
end;

procedure TfmMain.btInvScladClick(Sender: TObject);
begin
  LoadFormInv;
end;

procedure TfmMain.btMoveToScladClick(Sender: TObject);
begin
  LoadFormMoveToSclad;
end;

procedure TfmMain.BuildValList;
begin
  qVal.Close;
  qVal.Prepare;
  qVal.Active := true;
  if qVal.RecordCount > 0 then
  begin
    qVal.First;
    repeat
      DistValut.Add(qVal.FieldByName('NO_VAL').AsInteger, qVal.FieldByName('NAZVAN').AsString);
      qVal.Next;
    until qVal.Eof;
  end;
end;

procedure TfmMain.btCloseClick(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TfmMain.UpdateSclad;
begin
  StartMainTransaction;
  qUpdSclad.Active := false;
  qUpdSclad.Prepare;
  qUpdSclad.Execute;
  IBT.Commit;
end;

procedure TfmMain.ZiphelpShowHelp(Sender: TObject; AUrl: String);
begin
  ZiphelpViewer.Webbrowser.Navigate(AUrl);
  ZiphelpViewer.Show;  //display help window
end;

procedure ShowInfo(T: string);
begin
  TDialogService.PreferredMode := TDialogService.TPreferredMode.Sync;
  FMX.DialogService.TDialogService.MessageDialog(T, TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], TMsgDlgBtn.mbOK, -1, nil);
end;

procedure ShowError(T: string);
begin
  TDialogService.PreferredMode := TDialogService.TPreferredMode.Sync;
  FMX.DialogService.TDialogService.MessageDialog(T, TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], TMsgDlgBtn.mbOK, -1, nil);
end;

function ShowQuestion(T: string): Boolean;
var
  f: Boolean;
begin
  f := False;
  TDialogService.PreferredMode := TDialogService.TPreferredMode.Sync;
  FMX.DialogService.TDialogService.MessageDialog(T, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], TMsgDlgBtn.mbNo, -1,
    procedure(const AResult: TModalResult)
    begin
      if (AResult = mrYes) then
      begin
        f := true;
      end;
    end);
  Result := f;
end;

function getStartProgrammDir: string;
var
  S: string;
begin
  S := (ExtractFilePath(ParamStr(0)));
  Result := S;
end;

procedure ShowNotify(S: string);
{$IFDEF MSWindows}
var
  LChannel: TChannel;
{$ENDIF}
begin
   // Оповещение немодальное
  {$IFDEF MACOS}
  var ANotification: NSUserNotification := TNSUserNotification.Wrap(TNSUserNotification.Alloc.init);
  ANotification.setTitle(StrToNSStr('Мастер обуви'));
  ANotification.setSubtitle(StrToNSStr('Предупреждение'));
  ANotification.setInformativeText(StrToNSStr(S));
  ANotification.setSoundName(NSUserNotificationDefaultSoundName);
  var ANotificationCenter: NSUserNotificationCenter := TNSUserNotificationCenter.Wrap(TNSUserNotificationCenter.OCClass.defaultUserNotificationCenter);
  ANotificationCenter.deliverNotification(ANotification);
  {$ENDIF}
  {$IFDEF MSWindows}
  if not Assigned(NtC) then
  begin
    NtC := tNotificationCenter.Create(fmMain);
    NtC.PlatformInitialize;
  end;
  if NtC.Supported then
  begin
    LChannel := NtC.CreateChannel;
    try
      LChannel.Id := 'MyChannel';
      LChannel.Title := LChannel.Id;
      LChannel.Importance := TImportance.High;
      NtC.CreateOrUpdateChannel(LChannel);
      Nt := NtC.CreateNotification;
      Nt.Name := 'Рабочее место продавца';
      Nt.Title := 'Информация';
      Nt.AlertBody := S;
      Nt.ChannelId := 'MyChannel';
      NtC.PresentNotification(Nt);
    finally
      LChannel.Free;
    end;
  end;
  {$ENDIF}
  {$IFDEF LINUX}
  _system(PAnsiChar(AnsiString('notify-send "Информация" "' + S + '"')));
  {$ENDIF}
end;

procedure myCreateGUID(var P: string);
var
  S: string[36];
  MyGuid0: TGUID;
begin
  CreateGUID(MyGuid0);
  S := GUIDToString(MyGuid0);
  S := Copy(S, 2, length(S) - 1);
  P := StringReplace(S, '-', '', [rfReplaceAll]);
end;

end.

