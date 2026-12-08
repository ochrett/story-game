program RUANG10Guide;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, uMain, uCalcLogic, uGuideData;

begin
  RequireDerivedFormResource := True;
  Application.Title := 'RUANG 10 Guidebook';
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
