unit Taif.util.Messages;

interface

type

  TMsgDlg = class
  public
    class procedure Information(const AMsg: string); static;
    class procedure InformationFmt(
      const AMsg: string;
      const AArgs: array of const
    ); static;

    class function Confirmation(const AMsg: string): boolean; static;
    class function ConfirmationFmt(
      const AMsg: string;
      const AArgs: array of const
    ): boolean; static;

    class procedure Error(const AMsg: string); static;
  end;

implementation

uses
  Vcl.Forms, Winapi.Windows, System.UITypes, System.SysUtils;

{ TMsgDlg }

class function TMsgDlg.Confirmation(const AMsg: string): boolean;
begin
  Result := Application.MessageBox(
    PWideChar(AMsg),
    'Confirmação',
    MB_YESNO + MB_ICONQUESTION
  ) = mrYes;
end;

class function TMsgDlg.ConfirmationFmt(const AMsg: string;
  const AArgs: array of const): boolean;
begin
  Result := Confirmation(Format(AMsg, AArgs));
end;

class procedure TMsgDlg.Error(const AMsg: string);
begin
  Application.MessageBox(
    PWideChar(AMsg),
    'Erro',
    MB_OK + MB_ICONERROR
  );
end;

class procedure TMsgDlg.Information(const AMsg: string);
begin
  Application.MessageBox(
    PWideChar(AMsg),
    'Informação',
    MB_OK + MB_ICONINFORMATION
  );
end;

class procedure TMsgDlg.InformationFmt(const AMsg: string;
  const AArgs: array of const);
begin
  Information(Format(AMsg, AArgs));
end;

end.
