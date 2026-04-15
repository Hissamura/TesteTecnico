unit ViaCepService;

interface

uses
  System.JSON;

type
  TViaCepService = class
  public
    class function Consultar(ACEP: string): TJSONObject;
  end;

implementation

uses
  System.Net.HttpClient,
  System.SysUtils;

class function TViaCepService.Consultar(ACEP: string): TJSONObject;
var
  Http: THTTPClient;
  Resp: string;
begin
  Http := THTTPClient.Create;
  try
    Resp := Http
      .Get('https://viacep.com.br/ws/' + ACEP + '/json/')
      .ContentAsString;

    Result := TJSONObject.ParseJSONValue(Resp) as TJSONObject;
  finally
    Http.Free;
  end;
end;

end.

