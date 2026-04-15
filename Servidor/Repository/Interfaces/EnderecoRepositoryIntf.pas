unit EnderecoRepositoryIntf;

interface

uses
  FireDAC.Comp.Client,
  System.Generics.Collections,
  Endereco;

type
  IEnderecoRepository = interface
    ['{9F9C4A6E-7A2D-4F93-A2E6-9B7D2A7C1F01}']

    procedure Inserir(AIdPessoa: Int64; const ACep: string);
    procedure Atualizar(AIdPessoa: Int64;const ACep: string);
    procedure Excluir(AIdPessoa: Int64);
  end;

implementation

end.

