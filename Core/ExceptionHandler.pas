unit ExceptionHandler;

interface

uses
  System.SysUtils, System.Classes, Vcl.Forms, Vcl.Dialogs, System.UITypes;

type
  TExceptionType = (etInfo, etWarning, etError, etCritical);
  
  TExceptionHandler = class
  private
    class var FInstance: TExceptionHandler;
    class function GetInstance: TExceptionHandler; static;
    procedure LogException(const AException: Exception; const AContext: string);
    function GetExceptionTypeFromException(const AException: Exception): TExceptionType;
    function GetDialogTypeFromExceptionType(const AExceptionType: TExceptionType): TMsgDlgType;
    function FormatExceptionMessage(const AException: Exception; const AContext: string): string;
  public
    class property Instance: TExceptionHandler read GetInstance;
    
    // Métodos principais para tratamento de exceções
    procedure HandleException(const AException: Exception; const AContext: string = '');
    procedure HandleExceptionWithType(const AException: Exception; const AExceptionType: TExceptionType; const AContext: string = '');
    
    // Métodos para diferentes tipos de exceções
    procedure ShowInfo(const AMessage: string; const AContext: string = '');
    procedure ShowWarning(const AMessage: string; const AContext: string = '');
    procedure ShowError(const AMessage: string; const AContext: string = '');
    procedure ShowCriticalError(const AMessage: string; const AContext: string = '');
    
    // Método para validação com exceção customizada
    procedure ValidateAndRaise(const ACondition: Boolean; const AMessage: string; const AExceptionClass: ExceptClass = nil);
    
    // Destructor
    class destructor Destroy;
  end;
  
  // Exceções customizadas
  EBusinessException = class(Exception);
  EValidationException = class(Exception);
  EDatabaseException = class(Exception);
  EConnectionException = class(Exception);

implementation

uses
  System.IOUtils;

const
  LOG_FILE_NAME = 'sistema_log.txt';
  MAX_LOG_SIZE = 1024 * 1024; // 1MB

{ TExceptionHandler }

class function TExceptionHandler.GetInstance: TExceptionHandler;
begin
  if not Assigned(FInstance) then
    FInstance := TExceptionHandler.Create;
  Result := FInstance;
end;

class destructor TExceptionHandler.Destroy;
begin
  if Assigned(FInstance) then
    FInstance.Free;
end;

procedure TExceptionHandler.HandleException(const AException: Exception; const AContext: string);
var
  ExceptionType: TExceptionType;
begin
  if not Assigned(AException) then
    Exit;
    
  ExceptionType := GetExceptionTypeFromException(AException);
  HandleExceptionWithType(AException, ExceptionType, AContext);
end;

procedure TExceptionHandler.HandleExceptionWithType(const AException: Exception; 
  const AExceptionType: TExceptionType; const AContext: string);
var
  DialogType: TMsgDlgType;
  Message: string;
begin
  if not Assigned(AException) then
    Exit;
    
  try
    // Log da exceção
    LogException(AException, AContext);
    
    // Formatar mensagem
    Message := FormatExceptionMessage(AException, AContext);
    
    // Determinar tipo de diálogo
    DialogType := GetDialogTypeFromExceptionType(AExceptionType);
    
    // Exibir mensagem para o usuário
    MessageDlg(Message, DialogType, [mbOK], 0);
    
    // Se for erro crítico, encerrar aplicação
    if AExceptionType = etCritical then
    begin
      MessageDlg('O sistema será encerrado devido a um erro crítico.', mtError, [mbOK], 0);
      Application.Terminate;
    end;
    
  except
    on E: Exception do
    begin
      // Fallback em caso de erro no próprio handler
      MessageDlg('Erro interno no sistema de tratamento de exceções: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TExceptionHandler.ShowInfo(const AMessage: string; const AContext: string);
begin
  MessageDlg(AMessage, mtInformation, [mbOK], 0);
  if AContext <> '' then
    LogException(Exception.Create(AMessage), AContext);
end;

procedure TExceptionHandler.ShowWarning(const AMessage: string; const AContext: string);
begin
  MessageDlg(AMessage, mtWarning, [mbOK], 0);
  if AContext <> '' then
    LogException(Exception.Create(AMessage), AContext);
end;

procedure TExceptionHandler.ShowError(const AMessage: string; const AContext: string);
begin
  MessageDlg(AMessage, mtError, [mbOK], 0);
  if AContext <> '' then
    LogException(Exception.Create(AMessage), AContext);
end;

procedure TExceptionHandler.ShowCriticalError(const AMessage: string; const AContext: string);
begin
  MessageDlg(AMessage, mtError, [mbOK], 0);
  if AContext <> '' then
    LogException(Exception.Create(AMessage), AContext);
  MessageDlg('O sistema será encerrado devido a um erro crítico.', mtError, [mbOK], 0);
  Application.Terminate;
end;

procedure TExceptionHandler.ValidateAndRaise(const ACondition: Boolean; 
  const AMessage: string; const AExceptionClass: ExceptClass);
var
  ExceptionClass: ExceptClass;
begin
  if not ACondition then
  begin
    ExceptionClass := AExceptionClass;
    if not Assigned(ExceptionClass) then
      ExceptionClass := EValidationException;
      
    raise ExceptionClass.Create(AMessage);
  end;
end;

function TExceptionHandler.GetExceptionTypeFromException(const AException: Exception): TExceptionType;
begin
  Result := etError; // Default
  
  if AException is EBusinessException then
    Result := etWarning
  else if AException is EValidationException then
    Result := etWarning
  else if AException is EDatabaseException then
    Result := etError
  else if AException is EConnectionException then
    Result := etCritical
  else if AException is EOutOfMemory then
    Result := etCritical
  else if AException is EAccessViolation then
    Result := etCritical;
end;

function TExceptionHandler.GetDialogTypeFromExceptionType(const AExceptionType: TExceptionType): TMsgDlgType;
begin
  case AExceptionType of
    etInfo: Result := mtInformation;
    etWarning: Result := mtWarning;
    etError: Result := mtError;
    etCritical: Result := mtError;
  else
    Result := mtError;
  end;
end;

function TExceptionHandler.FormatExceptionMessage(const AException: Exception; const AContext: string): string;
begin
  Result := AException.Message;
  
  if AContext <> '' then
    Result := Format('[%s] %s', [AContext, Result]);
    
  // Adicionar informações técnicas em modo debug
  {$IFDEF DEBUG}
  if AException.StackTrace <> '' then
    Result := Result + sLineBreak + sLineBreak + 'Stack Trace:' + sLineBreak + AException.StackTrace;
  {$ENDIF}
end;

procedure TExceptionHandler.LogException(const AException: Exception; const AContext: string);
var
  LogFile: string;
  LogText: string;
  FileStream: TFileStream;
  StringStream: TStringStream;
begin
  try
    LogFile := TPath.Combine(ExtractFilePath(Application.ExeName), LOG_FILE_NAME);
    
    // Verificar tamanho do arquivo de log
    if TFile.Exists(LogFile) and (TFile.GetSize(LogFile) > MAX_LOG_SIZE) then
    begin
      // Fazer backup e criar novo arquivo
      TFile.Move(LogFile, ChangeFileExt(LogFile, '.bak'));
    end;
    
    // Formatar texto do log
    LogText := Format('[%s] [%s] %s: %s%s', [
      FormatDateTime('dd/mm/yyyy hh:nn:ss', Now),
      AException.ClassName,
      AContext,
      AException.Message,
      sLineBreak
    ]);
    
    // Escrever no arquivo
    StringStream := TStringStream.Create(LogText, TEncoding.UTF8);
    try
      if TFile.Exists(LogFile) then
        FileStream := TFileStream.Create(LogFile, fmOpenWrite or fmShareDenyWrite)
      else
        FileStream := TFileStream.Create(LogFile, fmCreate or fmShareDenyWrite);
      
      try
        FileStream.Seek(0, soEnd);
        FileStream.CopyFrom(StringStream, 0);
      finally
        FileStream.Free;
      end;
    finally
      StringStream.Free;
    end;
    
  except
    // Não fazer nada se não conseguir logar
    // Evita loop infinito de exceções
  end;
end;

end.