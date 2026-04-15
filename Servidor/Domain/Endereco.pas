unit Endereco;

interface

type
  TEndereco = class
  private
    FId: Int64;
    FCep: string;
  public
    property Id: Int64 read FId write FId;
    property Cep: string read FCep write FCep;
  end;

implementation

end.

