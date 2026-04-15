unit FDConnectionFactory;

interface

uses
  FireDAC.Comp.Client;

type
  TFDConnectionFactory = class
  public
    class function NewConnection: TFDConnection;
  end;

implementation

uses
  System.SysUtils;

class function TFDConnectionFactory.NewConnection: TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  try
    Result.DriverName := 'PG';

    // Ajuste conforme seu ambiente
    Result.Params.Values['Server']   := 'localhost';
    Result.Params.Values['Database'] := '';
    Result.Params.Values['User_Name'] := 'postgres';
    Result.Params.Values['Password']  := '';
    Result.Params.Values['Port']      := '5432';

    Result.LoginPrompt := False;
    Result.Connected := True;
  except
    Result.Free;
    raise;
  end;
end;

end.

