unit uPessoa;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, PessoaApiService,
  Vcl.Mask, Vcl.ComCtrls, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, Data.DB, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  Vcl.Buttons, Vcl.Grids, Vcl.DBGrids, System.JSON;

type
  TfrmPessoa = class(TForm)
    PageControl1: TPageControl;
    tabPesquisa: TTabSheet;
    tabManutencao: TTabSheet;
    edtDocumento: TEdit;
    edtNome: TEdit;
    edtSobrenome: TEdit;
    btnSalvar: TButton;
    lblDocumento: TLabel;
    edtNatureza: TEdit;
    lblNatureza: TLabel;
    lblNome: TLabel;
    lblSobrenome: TLabel;
    lblCEP: TLabel;
    edtCEP: TMaskEdit;
    btnAtualizarCEP: TButton;
    mtPessoa: TFDMemTable;
    dsPessoa: TDataSource;
    mtEndereco: TFDMemTable;
    dsEndereco: TDataSource;
    btnPesquisar: TBitBtn;
    edtDocumentoPesq: TEdit;
    grPessoas: TDBGrid;
    grEnderecos: TDBGrid;
    lblDocumentoPesq: TLabel;
    lblNomePesq: TLabel;
    edtNomePesq: TEdit;
    btnApagar: TBitBtn;
    btnNovo: TBitBtn;
    btnEditar: TBitBtn;
    btnImportarLote: TButton;
    OpenDialog1: TOpenDialog;
    ProgressBar1: TProgressBar;
    lblRegistros: TLabel;
    procedure btnPesquisarClick(Sender: TObject);
    procedure mtPessoaAfterScroll(DataSet: TDataSet);
    procedure btnEditarClick(Sender: TObject);
    procedure btnApagarClick(Sender: TObject);
    procedure btnImportarLoteClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnAtualizarCEPClick(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure grPessoasDblClick(Sender: TObject);
    procedure grEnderecosDblClick(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
  private
    FIdPessoaEdicao: Int64;
    procedure LimparCampos;
    procedure AjustarDisplayWidth(ADataSet: TDataSet; const AField: string; AWidth: Integer);
    procedure AjustarTamanhoCampos;
    procedure EditarRegistro;
  public
    { Public declarations }
  end;

var
  frmPessoa: TfrmPessoa;

implementation

{$R *.dfm}

procedure TFrmPessoa.btnEditarClick(Sender: TObject);
begin
  EditarRegistro;
end;

procedure TFrmPessoa.EditarRegistro;
begin
  if mtPessoa.IsEmpty then
  begin
    ShowMessage('Selecione um registro.');
    Exit;
  end;

  // guarda o ID
  FIdPessoaEdicao := mtPessoa.FieldByName('id').AsLargeInt;

  // preenche os campos da aba Manutenção
  edtDocumento.Text := mtPessoa.FieldByName('documento').AsString;
  edtNatureza.Text := mtPessoa.FieldByName('natureza').AsString;
  edtNome.Text     := Copy(mtPessoa.FieldByName('nome').AsString, 1,
                            Pos(' ', mtPessoa.FieldByName('nome').AsString) - 1);
  edtSobrenome.Text     := Copy(mtPessoa.FieldByName('nome').AsString,
                            Pos(' ', mtPessoa.FieldByName('nome').AsString) + 1,
                            MaxInt);
  edtCEP.Text       := mtPessoa.FieldByName('cep').AsString;

  // vai para a aba Manutenção
  PageControl1.ActivePage := tabManutencao;

  // foco no primeiro campo
  edtNatureza.SetFocus;
end;

procedure TFrmPessoa.btnImportarLoteClick(Sender: TObject);
var
  SL: TStringList;
  I: Integer;
  Campos: TArray<string>;
  JsonArray: TJSONArray;
  Obj: TJSONObject;
begin
  if not OpenDialog1.Execute then
    Exit;

  SL := TStringList.Create;
  JsonArray := TJSONArray.Create;
  try
    SL.LoadFromFile(OpenDialog1.FileName, TEncoding.UTF8);

    for I := 0 to SL.Count - 1 do
    begin
      if Trim(SL[I]) = '' then
        Continue;

      Campos := SL[I].Split([';']);

      if Length(Campos) < 5 then
        Continue; // linha inválida, ignora

      Obj := TJSONObject.Create;
      Obj.AddPair('natureza', TJSONNumber.Create(StrToIntDef(Campos[0], 1)));
      Obj.AddPair('documento', Campos[1]);
      Obj.AddPair('nomePrimeiro', Campos[2]);
      Obj.AddPair('nomeSegundo', Campos[3]);
      Obj.AddPair('cep', Campos[4]);

      JsonArray.Add(Obj);
    end;

    TPessoaApiService.InserirLote(JsonArray);

    ShowMessage(Format('Importa��o conclu�da (%d registros)', [JsonArray.Count]));
  finally
    SL.Free;
    JsonArray.Free;
  end;
end;


procedure TFrmPessoa.btnNovoClick(Sender: TObject);
begin
  // limpa qualquer estado anterior
  LimparCampos;

  // garante modo inserção
  FIdPessoaEdicao := 0;

  // muda para aba de manutenção
  PageControl1.ActivePage := tabManutencao;

  // foco no primeiro campo
  edtNatureza.SetFocus;
end;

procedure TfrmPessoa.btnPesquisarClick(Sender: TObject);
var
  Arr: TJSONArray;
  Obj: TJSONObject;
  I: Integer;
begin

  mtPessoa.Close;
  mtPessoa.Open;
  mtEndereco.Close;
  mtEndereco.Open;

  Arr := TPessoaApiService.BuscarPessoas(
    edtDocumentoPesq.Text,
    edtNomePesq.Text
  );

  ProgressBar1.Max := Arr.Count;

  mtPessoa.DisableControls;
  mtEndereco.DisableControls;

  try
    for I := 0 to Arr.Count - 1 do
    begin
      Obj := Arr.Items[I] as TJSONObject;

      mtPessoa.Append;
      mtPessoa.FieldByName('id').AsLargeInt :=
        Obj.GetValue<Integer>('id');
      mtPessoa.FieldByName('idendereco').AsLargeInt :=
        Obj.GetValue<Integer>('idendereco');
      mtPessoa.FieldByName('natureza').AsLargeInt :=
        Obj.GetValue<Integer>('natureza');
      mtPessoa.FieldByName('documento').AsString :=
        Obj.GetValue<string>('documento');
      mtPessoa.FieldByName('nome').AsString :=
        Obj.GetValue<string>('nome');
      mtPessoa.FieldByName('cep').AsString :=
        Obj.GetValue<string>('cep');
      mtPessoa.Post;

      mtEndereco.Append;
      mtEndereco.FieldByName('idendereco').AsLargeInt :=
        Obj.GetValue<Integer>('idendereco');
      mtEndereco.FieldByName('cep').AsString :=
        Obj.GetValue<string>('cep');
      mtEndereco.FieldByName('uf').AsString :=
        Obj.GetValue<string>('uf');
      mtEndereco.FieldByName('cidade').AsString :=
        Obj.GetValue<string>('cidade');
      mtEndereco.FieldByName('bairro').AsString :=
        Obj.GetValue<string>('bairro');
      mtEndereco.FieldByName('logradouro').AsString :=
        Obj.GetValue<string>('logradouro');
      mtEndereco.FieldByName('complemento').AsString :=
        Obj.GetValue<string>('complemento');
      mtEndereco.Post;

      ProgressBar1.Position := ProgressBar1.Position + 1;
      lblRegistros.Caption := 'Carregando... ' + IntTostr(ProgressBar1.Position) + ' / ' + IntToStr(Arr.Count);
      Application.ProcessMessages;

    end;
    AjustarTamanhoCampos;
    lblRegistros.Caption := IntToStr(Arr.Count) + ' Registros Carregados.';
  finally
    Arr.Free;
    mtPessoa.EnableControls;
    mtEndereco.EnableControls;
    mtPessoa.First;
    ProgressBar1.Position:=0;
  end;
end;

procedure TFrmPessoa.AjustarTamanhoCampos;
begin

  // mtPessoa
  AjustarDisplayWidth(mtPessoa, 'id', 8);
  AjustarDisplayWidth(mtPessoa, 'natureza', 8);
  AjustarDisplayWidth(mtPessoa, 'documento', 18);
  AjustarDisplayWidth(mtPessoa, 'nome', 40);
  AjustarDisplayWidth(mtPessoa, 'cep', 12);
  AjustarDisplayWidth(mtPessoa, 'idendereco', 10);

  // mtEndereco
  AjustarDisplayWidth(mtEndereco, 'idendereco', 10);
  AjustarDisplayWidth(mtEndereco, 'cep', 12);
  AjustarDisplayWidth(mtEndereco, 'uf', 6);
  AjustarDisplayWidth(mtEndereco, 'cidade', 25);
  AjustarDisplayWidth(mtEndereco, 'bairro', 20);
  AjustarDisplayWidth(mtEndereco, 'logradouro', 35);
  AjustarDisplayWidth(mtEndereco, 'complemento', 30);
end;

procedure TFrmPessoa.btnSalvarClick(Sender: TObject);
begin
  if FIdPessoaEdicao = 0 then
  begin
    // INSERT
    TPessoaApiService.InserirPessoa(
      StrToInt(edtNatureza.Text),
      edtDocumento.Text,
      edtNome.Text,
      edtSobrenome.Text,
      edtCEP.Text
    );

    ShowMessage('Pessoa cadastrada com sucesso');
  end
  else
  begin
    // UPDATE
    TPessoaApiService.AtualizarPessoa(
      FIdPessoaEdicao,
      StrToInt(edtNatureza.Text),
      edtDocumento.Text,
      edtNome.Text,
      edtSobrenome.Text,
      edtCEP.Text
    );

    ShowMessage('Pessoa atualizada com sucesso');
  end;

  // limpa estado
  FIdPessoaEdicao := 0;
  LimparCampos;

  // volta para pesquisa
  PageControl1.ActivePage := tabPesquisa;
end;


procedure TfrmPessoa.grPessoasDblClick(Sender: TObject);
begin
  EditarRegistro;
end;

procedure TfrmPessoa.grEnderecosDblClick(Sender: TObject);
begin
  EditarRegistro;
end;

procedure TfrmPessoa.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TfrmPessoa.FormCreate(Sender: TObject);
begin
  mtPessoa.Close;
  mtPessoa.FieldDefs.Clear;
  mtPessoa.FieldDefs.Add('id', ftInteger);
  mtPessoa.FieldDefs.Add('natureza', ftInteger);
  mtPessoa.FieldDefs.Add('documento', ftString, 20);
  mtPessoa.FieldDefs.Add('nome', ftString, 200);
  mtPessoa.FieldDefs.Add('cep', ftString, 15);
  mtPessoa.FieldDefs.Add('idendereco', ftInteger);
  mtPessoa.CreateDataSet;

  mtEndereco.Close;
  mtEndereco.FieldDefs.Clear;
  mtEndereco.FieldDefs.Add('idendereco', ftInteger);
  mtEndereco.FieldDefs.Add('cep', ftString, 15);
  mtEndereco.FieldDefs.Add('uf', ftString, 50);
  mtEndereco.FieldDefs.Add('cidade', ftString, 100);
  mtEndereco.FieldDefs.Add('bairro', ftString, 50);
  mtEndereco.FieldDefs.Add('logradouro', ftString, 100);
  mtEndereco.FieldDefs.Add('complemento', ftString, 100);
  mtEndereco.CreateDataSet;
end;

procedure TfrmPessoa.AjustarDisplayWidth(ADataSet: TDataSet; const AField: string; AWidth: Integer);
begin
  if Assigned(ADataSet.FindField(AField)) then
    ADataSet.FieldByName(AField).DisplayWidth := AWidth;
end;

procedure TfrmPessoa.mtPessoaAfterScroll(DataSet: TDataSet);
var idEndereco : integer;
begin

  idEndereco := -1;

  if mtPessoa.FieldByName('idendereco').AsInteger > 0 then
    idEndereco := mtPessoa.FieldByName('idendereco').AsInteger;

  mtEndereco.Filtered := False;
  mtEndereco.Filter := 'idendereco = ' + IntToStr(idEndereco);
  mtEndereco.Filtered := True;
end;

procedure TfrmPessoa.PageControl1Change(Sender: TObject);
begin
  if PageControl1.ActivePage =  tabPesquisa then
    LimparCampos;
end;

procedure TfrmPessoa.btnApagarClick(Sender: TObject);
var
  Id: Int64;
begin
  if mtPessoa.IsEmpty then
  begin
    ShowMessage('Selecione um registro.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este registro?',
                mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Id := mtPessoa.FieldByName('id').AsLargeInt;

  TPessoaApiService.ExcluirPessoa(Id);

  ShowMessage('Registro exclu�do');

  btnPesquisarClick(nil);
end;

procedure TFrmPessoa.btnAtualizarCEPClick(Sender: TObject);
begin
  if MessageDlg('Deseja realmente atualizar todos os endere�os pelo CEP?',
                mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  TPessoaApiService.AtualizarEnderecosViaCep;
  ShowMessage('Atualiza��o de endere�os iniciada');
end;

procedure TFrmPessoa.LimparCampos;
begin
  edtNatureza.Clear;
  edtDocumento.Clear;
  edtNome.Clear;
  edtSobrenome.Clear;
  edtCEP.Clear;

  // garante novo cadastro
  FIdPessoaEdicao := 0;
end;


end.
