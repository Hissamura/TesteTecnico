unit Pessoa;

interface

uses
  Endereco;

type
  TPessoa = class
  private
    FId: Int64;
    FNatureza: SmallInt;
    FDocumento: string;
    FNomePrimeiro: string;
    FNomeSegundo: string;
    FDataRegistro: TDate;
    FEndereco: TEndereco;
  public
    constructor Create;
    destructor Destroy; override;

    property Id: Int64 read FId write FId;
    property Natureza: SmallInt read FNatureza write FNatureza;
    property Documento: string read FDocumento write FDocumento;
    property NomePrimeiro: string read FNomePrimeiro write FNomePrimeiro;
    property NomeSegundo: string read FNomeSegundo write FNomeSegundo;
    property DataRegistro: TDate read FDataRegistro write FDataRegistro;
    property Endereco: TEndereco read FEndereco;
  end;

implementation

constructor TPessoa.Create;
begin
  inherited;
  FEndereco := TEndereco.Create;
end;

destructor TPessoa.Destroy;
begin
  FEndereco.Free;
  inherited;
end;

end.

