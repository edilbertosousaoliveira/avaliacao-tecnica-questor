unit Taif.connection.ConfigConnection;

interface

uses
  System.SysUtils, System.IniFiles, Taif.connection.DatabaseType;

type

  TConfigConnection = class
  private
    FDatabaseType: TDatabaseType;
    FHost: string;
    FDatabase: string;
    FUser: string;
    FPassword: string;
    FPort: Integer;

    FFileName: string;
    FSection: string;

    function IsConfigured: boolean;
    procedure Load;

    procedure SetDatabaseType(const Value: TDatabaseType);
  public
    constructor Create;

    class function Exists: boolean;

    procedure Save;

    property DatabaseType: TDatabaseType read FDatabaseType write SetDatabaseType;
    property Host: string read FHost write FHost;
    property Database: string read FDatabase write FDatabase;
    property User: string read FUser write FUser;
    property Password: string read FPassword write FPassword;
    property Port: Integer read FPort write FPort;
  end;

implementation

{ TConfigConnection }

constructor TConfigConnection.Create;
begin
  FFileName := ExtractFilePath(ParamStr(0)) + 'config-db.ini';
  Load;
end;

class function TConfigConnection.Exists: boolean;
var
  vConfig: TConfigConnection;
begin
  vConfig := TConfigConnection.Create;
  try
    Result := vConfig.IsConfigured;
  finally
    vConfig.Free;
  end;
end;

function TConfigConnection.IsConfigured: boolean;
begin
  Result := FileExists(FFileName);
end;

procedure TConfigConnection.Load;
var
  vIni: TIniFile;
begin
  if not IsConfigured then
    Exit;

  vIni := TIniFile.Create(FFileName);
  try
    DatabaseType := TDatabaseType(vIni.ReadInteger('Database', 'Type', 0));
    Host := vIni.ReadString(FSection, 'Host', '');
    Database := vIni.ReadString(FSection, 'Database', '');
    User := vIni.ReadString(FSection, 'User', '');
    Password := vIni.ReadString(FSection, 'Password', '');
    Port := vIni.ReadInteger(FSection, 'Port', 0);
  finally
    vIni.Free;
  end;
end;

procedure TConfigConnection.Save;
var
  vIni: TIniFile;
begin
  vIni := TIniFile.Create(FFileName);
  try
    vIni.WriteInteger('Database', 'Type', Ord(FDatabaseType));

    vIni.WriteString(FSection, 'Host', FHost);
    vIni.WriteString(FSection, 'Database', FDatabase);
    vIni.WriteString(FSection, 'User', FUser);
    vIni.WriteString(FSection, 'Password', FPassword);
    vIni.WriteInteger(FSection, 'Port', FPort);
    vIni.UpdateFile;
  finally
    vIni.Free;
  end;
end;

procedure TConfigConnection.SetDatabaseType(const Value: TDatabaseType);
begin
  FDatabaseType := Value;
  FSection := FDatabaseType.Name;
end;

end.

