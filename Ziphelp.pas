{*******************************************************}
{            Ziphelp Viewer Template for FMX            }
{                     Version 1.0                       }
{                Released September 2023                }
{                                                       }
{          Copyright(c) 2023 EC Software GmbH           }
{         http://www.helpandmanual.com/ziphelp/         }
{                                                       }
{  This source code is subject to the terms of the      }
{  GNU General Public License as published by the       }
{  Free Software Foundation, either version 3 of the    }
{  License, or (at your option) any later version.      }
{  https://www.gnu.org/licenses/gpl-3.0.html            }
{*******************************************************}

unit Ziphelp;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.IOUtils,
  Xml.XMLDoc, Xml.XMLIntf;

  {$IF CompilerVersion >= 32}
    {$DEFINE CONTEXID_IS_THELPCONTEXT}
  {$ENDIF}

type
  TOnShowHelp = procedure(Sender: TObject; AUrl: String) of object;

  EZiphelpError = class(Exception)
  end;

  TUrl = record
    title: String;
    href: String;
  end;
  PUrl = ^TUrl;

  TUrlList = record
    urlindexes: TIntegerDynArray;
  end;
  PUrllist = ^TUrllist;

  TZiphelp = class(TComponent)
  public type
    TOpenMode = (Closed, ZipFile, LocalFile, WebStream);
  private
    FOpenMode: TOpenMode;
    FFilename: String;
    FTempFolder, FLocalPath, FBaseLocation: String;
    FTitle: String;
    FUrls: TStringlist;
    FAliaslist: TStringlist;
    FAKeywords: TStringlist;
    FDefaultPage: String;
    FOnShowHelp: TOnShowHelp;
    procedure SetOpenMode(Value: TOpenMode);
    procedure InitSitemap(const AFilename: String); overload;
    procedure InitSitemap(const AStream: TStream); overload;
    function  GetFilesPrefix: String;
    function  GetIsOpen: Boolean;
    function  HrefByIndex(const AIndex: Integer): String;
  protected
    procedure DoShowHelp(const AUrl: String); virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function  OpenZipFile(const ZipFile: String): Boolean; virtual;
    function  OpenLocalFile(const HtmlFile: String): Boolean; virtual;
    function  OpenWeb(SitemapStream: TStream): Boolean; virtual;
    procedure Close; virtual;

    function  GetFileUrl(const AFile: String): String; virtual;

    procedure ListKeywords(AList: TStrings);
    procedure ListContexts(AList: TStrings);
    procedure ListAKeywords(AList: TStrings);
    procedure ListAKeywordEntries(const AAKeyword: String; AList: TStrings; const ReturnTitles: Boolean = true);

    function  ShowHelpDefaultPage: Boolean;
    function  ShowHelpKeyword(const AKeyword: String): Boolean;
    function  ShowHelpContext(const AContext: {$IFDEF CONTEXID_IS_THELPCONTEXT}THelpContext{$ELSE}Integer{$ENDIF}): Boolean;
    function  ShowHelpAKeyword(const AAKeyword: String; AIndex: Integer): Boolean;

    property  DefaultPage: String read FDefaultPage;
    property  Title: String read FTitle;
    property  OpenMode: TOpenMode read FOpenMode;
    property  IsOpen: Boolean read GetIsOpen;
  published
    property  OnShowHelp: TOnShowHelp read FOnShowHelp write FOnShowHelp;
  end;

const
  cSITEMAP = 'sitemap.xml';
  cINDEX = 'index.html';

implementation
uses
  System.Zip;

{ ---------------- TZiphelp ----------------- }

constructor TZiphelp.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FUrls := TStringlist.Create;        //not case-sensitive!

  FAliaslist := TStringlist.Create;   //not case-sensitive!
  FAliaslist.Duplicates := TDuplicates.dupIgnore;
  FAliaslist.Sorted := true;

  FAKeywords := TStringlist.Create;   //not case-sensitive!
  FAKeywords.Sorted := true;

  FOpenMode := TOpenMode.Closed;
  FOnShowHelp := nil;
  Close; //clears files and inits values
end;

destructor TZiphelp.Destroy;
begin
  if FTempFolder <> '' then
    Close;
  FAKeywords.Free;
  FAliaslist.Free;
  FUrls.Free;
  inherited;
end;

procedure TZiphelp.SetOpenMode(Value: TOpenMode);
begin
  if (FOpenMode <> Value) then
    FOpenMode := Value;
end;

function TZiphelp.GetIsOpen: Boolean;
begin
  result := FOpenMode <> TOpenMode.Closed;
end;

function TZiphelp.GetFilesPrefix: String;
begin
  case FOpenMode of
  TOpenMode.WebStream:
    result := '';
  else
  {$IFDEF MSWINDOWS}
    result := '';    //For MSIE and Edge/Chromium urls work better without the "file://" prefix -> creates file not found if url contains a "?" query part
  {$ELSE}
    result := 'file://';  //MacOS WebKit *requires* the "file://" prefix
  {$ENDIF}
  end;
end;

procedure TZiphelp.InitSitemap(const AFilename: String);
var
  F: TFilestream;
begin
  F := TFilestream.Create(AFilename, fmOpenRead or fmShareDenyNone);
  try
    InitSitemap(F);
  finally
    F.Free;
  end;
end;

procedure TZiphelp.InitSitemap(const AStream: TStream);

{ Ziphelp is an extension of the sitemap protocol by inserting an additonal <ziphelp> tag.
  This function parses the sitemap and imports the Ziphelp-related attributes.
  All attributes are optional.

  <ziphelp baseloc="string"                   //In zip/local files, this makes the url in <loc> a relative url
           keyword="string"                   //Alphanumeric ID. Relates to TControl.HelpKeyword
           context="integer"                  //Numeric ID. Relates to TControl.HelpContext
           akeywords="string,string,string"   //Comma-separated associative keyword(s)
           title="string"                     //Title of help system, title of an individual url
           href="string" />                   //Optional calling syntax in case it's not encoded in <loc> tag

  Example "sitemap.xml":

  <?xml version='1.0' encoding='UTF-8'?>
  <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
          xmlns:zh="http://ziphelp.org/schema/">
  	<zh:ziphelp baseloc="" title="Ziphelp Demo Test Help" />  <!--defines baseloc for all url tags, title of the help system-->
  	<url>
      <loc>content/index.html</loc>
      <priority>1</priority>
      <zh:ziphelp keyword="index" />   <!--Ziphelp information for this url-->
    </url>
    <url>
      <loc>content/main-topic.html</loc>
      <priority>1</priority>
      <zh:ziphelp keyword="main-topic" context="1000" akeywords="mykeyword1,mykeyword2,mykeyword3" title="Help for Main Window" />
    </url>
    <url>
      <loc>content/topic1.html</loc>
      <zh:ziphelp keyword="topic1" context="1001" akeywords="mykeyword1" title="Demo Test Help Topic 1" />
    </url>
    ...
  </urlset>     }


  function ParseSitemap(BaseNode: IXmlNode): String;
  const
    cNamespaceName = 'http://ziphelp.org/schema/';
    cZiphelp = 'ziphelp';      //do
    cBaseLoc = 'baseloc';      //not
    cContext = 'context';      //localize
    cKeyword = 'keyword';
    cAKeywords = 'akeywords';
    cTitle = 'title';
    cLang = 'lang';
    cHref = 'href';
  var
    globalZiphelpTag: String;
    i, l, k: integer;
    node: IXmlNode;
    lastIndex, currentIndex: Integer;
    strUrl: String;
    strKeyword, strContext, strAKeywords, strTitle, strHref: String;
    listAKeywords: TStringDynArray;
    lastPriority, currentPriority: Single;
    aUrl: PUrl;
    aUrlList: PUrlList;
  begin
    lastIndex := -1;
    lastPriority := 0;
    globalZiphelpTag := '';
    FBaseLocation := '';  //This one is a private variable, we keep it for the time the help is open

    for i := 0 to BaseNode.AttributeNodes.Count-1 do
    begin
      node := BaseNode.AttributeNodes.Nodes[i];
      if (cNamespaceName = node.nodeValue) and WideSameText(copy(node.nodeName,1,6), 'xmlns:') then  //do not localize
      begin
        globalZiphelpTag := Format('%s:%s', [copy(node.nodeName, 7, length(node.nodeName)-6), cZiphelp]);
        break;
      end;
    end;

    { Find the ziphelp tag under the document element }
    node := Basenode.Childnodes.FindNode('ziphelp', '');
    if assigned(node) then
    begin
      FBaseLocation := node.Attributes['baseloc'];
      strTitle      := node.Attributes['title'];
    end;

    { Iterate url tags }
    for i := 0 to BaseNode.ChildNodes.Count -1 do
    begin
      currentIndex := -1;
      currentPriority := 0;
      strUrl       := '';
      strContext   := '';
      strKeyword   := '';
      strAKeywords := '';
      strTitle     := '';
      strHref      := '';

      if WideSameText(BaseNode.ChildNodes[i].NodeName, 'url') then  //do not localize
      begin

        for l := 0 to BaseNode.ChildNodes[i].ChildNodes.Count -1 do
        begin
          node := BaseNode.ChildNodes[i].ChildNodes[l];
          if WideSameText(node.NodeName, 'loc') then     //do not localize
            strUrl := node.NodeValue
          else if WideSameText(node.NodeName, 'priority') then  //do not localize
            currentPriority := StrToFloatDef(Node.NodeValue, 0, TFormatSettings.Invariant)
          else if WideSameText(node.NodeName, globalZiphelpTag) then
          begin
            strContext   := node.Attributes[cContext];
            strKeyword   := node.Attributes[cKeyword];
            strAKeywords := node.Attributes[cAKeywords];
            strTitle     := node.Attributes[cTitle];
            strHref      := node.Attributes[cHref];
          end;
        end;

        if strUrl <> '' then
        begin
          if (FBaseLocation <> '') and WideSameText(copy(strUrl,1,length(FBaseLocation)), FBaseLocation) then
            Delete(strUrl, 1, length(FBaseLocation));

          new(AUrl);
          AUrl^.Title := strTitle;
          AUrl^.Href := strHref;

          currentIndex := FUrls.AddObject(strUrl, TObject(AUrl));

          { Duplicates in FAliaslist will be ignored without error }
          if strKeyword <> '' then
            FAliaslist.AddObject(strKeyword, TObject(currentIndex));
          if strContext <> '' then
            FAliaslist.AddObject('#' + strContext, TObject(currentIndex));

          if strAKeywords <> '' then
          begin
            listAKeywords := strAKeywords.Split([',']);
            for k := 0 to length(listAKeywords)-1 do
            begin
              if FAKeywords.Find(listAKeywords[k], l) then
                with PUrlList(FAKeywords.Objects[l])^ do
                begin
                  SetLength(urlindexes, length(urlindexes) + 1);
                  urlindexes[length(urlindexes)-1] := currentIndex;
                end
              else
                begin
                  new(AUrlList);
                  SetLength(AUrlList^.urlindexes, 1);
                  AUrlList^.urlindexes[0] := currentIndex;
                  FAKeywords.AddObject(listAKeywords[k], TObject(AUrlList));
                end;
            end;
          end;
        end;
      end;

      if (lastIndex = -1) or (currentPriority > lastPriority) then
      begin
        lastIndex := currentIndex;
        lastPriority := currentPriority;
      end;
    end;

    if lastIndex > -1 then
      result := HrefByIndex(lastIndex) //this is our default page
    else
      result := FDefaultPage;
  end;

var
  Guid: TGUID;
  sitemap: TXMLDocument;
begin
  sitemap := TXMLDocument.Create(self);
  sitemap.Options := sitemap.Options - [doAttrNull];
  try
    sitemap.LoadFromStream(AStream);
    FDefaultPage := ParseSitemap(sitemap.DocumentElement);
  finally
    FreeAndNil(sitemap);
  end;
end;

resourcestring
  cERRZIPHELPNOFILE = 'File name undefined';
  cERRZIPHELPFILENOTFOUND = 'File "%s" not found';

function TZiphelp.OpenZipFile(const ZipFile: String): Boolean;
var
  Guid: TGUID;
begin
  result := false;

  if (FOpenMode = TOpenMode.ZipFile) and WideSameText(FFilename, ZipFile) then
  begin
    result := true;
    exit; //zip file is already open
  end;
  Close;

  if (ZipFile = '') then
    raise EZiphelpError.Create(cERRZIPHELPNOFILE);

  if not FileExists(ZipFile) then
    raise EZiphelpError.CreateFMT(cERRZIPHELPFILENOTFOUND, [ZipFile]);

  FOpenMode := TOpenMode.ZipFile;
  FFileName := ZipFile;

  CreateGUID(Guid);
  FTempFolder := TPath.GetTempPath + copy(GUIDToString(Guid), 2, length(GUIDToString(Guid))-2);
  TDirectory.CreateDirectory(FTempFolder);
  TZipFile.ExtractZipFile(FFilename, FTempFolder);

  FLocalPath := FTempFolder + TPath.DirectorySeparatorChar;

  if FileExists(FLocalPath + cSITEMAP) then
    InitSitemap(FLocalPath + cSITEMAP);

  result := true;
end;

function TZiphelp.OpenLocalFile(const HtmlFile: String): Boolean;
begin
  result := false;

  if (FOpenMode = TOpenMode.LocalFile) and WideSameText(FFilename, HtmlFile) then
  begin
    result := true;
    exit; //local HTML file is already open
  end;
  Close;

  if (HtmlFile = '') then
    raise EZiphelpError.Create(cERRZIPHELPNOFILE);

  if not FileExists(HtmlFile) then
    raise EZiphelpError.CreateFMT(cERRZIPHELPFILENOTFOUND, [HtmlFile]);

  FOpenMode := TOpenMode.LocalFile;
  FFileName := HtmlFile;
  FLocalPath := ExtractFilePath(FFilename);

  if FileExists(FLocalPath + cSITEMAP) then
    InitSitemap(FLocalPath + cSITEMAP);

  result := true;
end;

function TZiphelp.OpenWeb(SitemapStream: TStream): Boolean;
begin
  result := false;

  if (FOpenMode = TOpenMode.WebStream) then
  begin
    result := true;
    exit; //zip file is already open
  end;
  Close;

  FOpenMode := TOpenMode.WebStream;
  try
    InitSitemap(SitemapStream);
  finally
    result := FUrls.Count > 0;
    if not result then
      Close;
  end;
end;

procedure TZiphelp.Close;
var
  intIndex: Integer;
begin
  if FTempFolder <> '' then
    TDirectory.Delete(FTempFolder, true);
  FDefaultPage := cINDEX;
  FTempFolder := '';
  FLocalPath := '';
  FBaseLocation := '';
  FFilename := '';
  FTitle := '';

  for intIndex := 0 to FUrls.Count-1 do
    if FUrls.Objects[intIndex] <> nil then
      Dispose(PUrl(FUrls.Objects[intIndex]));
  FUrls.Clear;

  FAliaslist.Clear;

  for intIndex := 0 to FAKeywords.Count-1 do
    if FAKeywords.Objects[intIndex] <> nil then
      Dispose(PUrllist(FAKeywords.Objects[intIndex]));
  FAKeywords.Clear;

  FOpenMode := TOpenMode.Closed;
end;

function TZiphelp.HrefByIndex(const AIndex: Integer): String;
begin
  result := PUrl(FUrls.Objects[AIndex])^.Href;
  if result = '' then
    result := FUrls[AIndex];
end;

function TZiphelp.GetFileUrl(const AFile: String): String;
resourcestring
  cERRZIPHELPNOTOPEN = 'Ziphelp not open';
var
  S: String;
begin
  result := '';

  case FOpenMode of
  TOpenMode.Closed:
    raise EZiphelpError.Create(cERRZIPHELPNOTOPEN);

  TOpenMode.WebStream:
    result := FBaseLocation + AFile;   //In "Web" mode, we take "file=url" at face value, there is no local path

  else
    if FLocalPath <> '' then
    begin
      { FLocalPath ends with a slash/backslash. If AFile starts with slash/backslash, remove it}
      S := AFile;
      while (S <> '') and CharInSet(S[1], ['/', '\', TPath.DirectorySeparatorChar]) do
        Delete(S, 1, 1);

      S := StringReplace(S, '/', TPath.DirectorySeparatorChar, [rfReplaceAll]);

      result := GetFilesPrefix + FLocalPath + S;
    end;
  end;
end;

function TZiphelp.ShowHelpDefaultPage: Boolean;
begin
  result := FDefaultPage <> '';
  if result then
    DoShowHelp(GetFileUrl(FDefaultPage));
end;

function TZiphelp.ShowHelpKeyword(const AKeyword: String): Boolean;
var
  intIndex: Integer;
begin
  if AKeyword = '' then
  begin
    result := false;
    exit;
  end;
  result := FAliasList.Find(AKeyword, intIndex);
  if result then
    DoShowHelp(GetFileUrl(HrefByIndex(Integer(FAliasList.Objects[intIndex]))));
end;

function TZiphelp.ShowHelpContext(const AContext: {$IFDEF CONTEXID_IS_THELPCONTEXT}THelpContext{$ELSE}Integer{$ENDIF}): Boolean;
var
  intIndex: Integer;
begin
  if AContext <= 0 then
  begin
    result := false;
    exit;
  end;
  result := FAliasList.Find('#' +IntToStr(AContext), intIndex);
  if result then
    DoShowHelp(GetFileUrl(HrefByIndex(Integer(FAliasList.Objects[intIndex]))));
end;

function TZiphelp.ShowHelpAKeyword(const AAKeyword: String; AIndex: Integer): Boolean;
var
  tmpUrls: TStringlist;
begin
  if AAKeyword = '' then
  begin
    result := false;
    exit;
  end;
  tmpUrls := TStringlist.Create;
  try
    ListAKeywordEntries(AAKeyword, tmpUrls, false); //returns files/urls, not titles
    result := tmpUrls.Count > 0;

    if result then
    begin
      if tmpUrls.Count = 1 then //Ignore AIndex, there is only 1 topic linked to this a-keyword
        AIndex := 0
      else begin
        if AIndex < 0 then
          AIndex := 0
        else if AIndex > tmpUrls.Count-1 then
          AIndex := tmpUrls.Count-1;
      end;
      DoShowHelp(GetFileUrl(tmpUrls[AIndex]));
    end;

  finally
    tmpUrls.Free;
  end;
end;

procedure TZiphelp.ListKeywords(AList: TStrings);
var
  k: Integer;
  s: string;
begin
  AList.BeginUpdate;
  try
    for k := 0 to FAliasList.Count-1 do
    begin
      s := FAliasList[k];
      if s[1] <> '#' then
        AList.Add(s);
    end;
  finally
    AList.EndUpdate;
  end;
end;

procedure TZiphelp.ListContexts(AList: TStrings);
var
  k: Integer;
  s: string;
begin
  AList.BeginUpdate;
  try
    for k := 0 to FAliasList.Count-1 do
    begin
      s := FAliasList[k];
      if s[1] = '#' then
      begin
        Delete(S,1,1);
        AList.Add(s);
      end;
    end;
  finally
    AList.EndUpdate;
  end;
end;

procedure TZiphelp.ListAKeywords(AList: TStrings);
var
  k: Integer;
begin
  AList.BeginUpdate;
  try
    for k := 0 to FAKeywords.Count-1 do
      AList.Add(FAKeywords[k]);
  finally
    AList.EndUpdate;
  end;
end;

procedure TZiphelp.ListAKeywordEntries(const AAKeyword: String; AList: TStrings; const ReturnTitles: Boolean = true);
var
  i, k: Integer;
  S: String;
begin
  if AAKeyword = '' then
    exit;

  if FAKeywords.Find(AAkeyword, k) then
    for i := 0 to length(PUrlList(FAKeywords.Objects[k])^.urlindexes)-1 do
    begin
      S := PUrl(FUrls.Objects[PUrlList(FAKeywords.Objects[k])^.urlindexes[i]])^.Title;
      if ReturnTitles and (S <> '') then
        AList.Add(S)
      else
        AList.Add(HrefByIndex(PUrlList(FAKeywords.Objects[k])^.urlindexes[i]));
    end;
end;

procedure TZiphelp.DoShowHelp(const AUrl: String);
resourcestring
  cERRZIPHELPCONNECTSHOWHELP = 'Please connect TZiphelp.OnHelp';
begin
  if not assigned(FOnShowHelp) then
    raise EZiphelpError.Create(cERRZIPHELPCONNECTSHOWHELP);

  FOnShowHelp(self, AUrl);
end;

end.
