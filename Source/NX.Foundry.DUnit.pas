{*******************************************************************************

  MIT License

  Copyright (c) 2012-2026 Dalija Prasnikar

  https://dalija.prasnikar.info

  Permission is hereby granted, free of charge, to any person obtaining a copy
  of this software and associated documentation files (the "Software"), to deal
  in the Software without restriction, including without limitation the rights
  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
  copies of the Software, and to permit persons to whom the Software is
  furnished to do so, subject to the following conditions:

  The above copyright notice and this permission notice shall be included in all
  copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
  SOFTWARE.

********************************************************************************}

unit NX.Foundry.DUnit;

{$I 'NX.inc'}

interface

uses
  {$IFDEF NAMESPACES}
  System.SysUtils,
  System.Classes,
  {$ELSE}
  SysUtils,
  Classes,
  SyncObjs,
  {$ENDIF}
  TestFramework,
  NX.Foundry;

type
  TNxTestCase = class(TTestCase)
  private
    fAutoPool: INxAutoReleasePool;
  protected
    procedure Invoke(aMethod: TTestMethod); override;
  public
    procedure AfterConstruction; override;
    procedure TearDown; override;
    property AutoPool: INxAutoReleasePool read fAutoPool;
  end;

  // make alias to replace original DUnit TTestCase class
  // to use the alias, NX.Foundry.DUnit must be declared after DUnit TestFramework in the uses clause
  TTestCase = TNxTestCase;

implementation

// ***** TNxTestCase *****

procedure TNxTestCase.TearDown;
begin
  inherited;
  fAutoPool.Clear;
end;

procedure TNxTestCase.AfterConstruction;
begin
  fAutoPool := NxAutoRelease.NewPool;
  inherited;
end;

procedure TNxTestCase.Invoke(AMethod: TTestMethod);
var
  Expected: ExceptClass;
begin
  NxExpect.ClearExpect;
  NxExpect.ClearThrown;
  try
    try
      inherited;
      NxExpect.VerifyThrown;
    except
      on E: Exception do
        begin
          Expected := NxExpect.ExpectedException;
          if (E is NxExpect.FailExceptionClass) or not Assigned(Expected) then
            raise;
          if E is Expected then
            NxExpect.DoExpect
          else
            NxExpect.FailThrow(NxExpect.FormatException(Expected), NxExpect.FormatException(E));
        end;
    end;
  finally
    NxExpect.ClearThrown;
    if NxExpect.ExpectCalled then
      CheckTrue(True);
  end;
end;

end.
