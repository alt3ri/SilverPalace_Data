local c_UMG_ProgressBarTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_ProgressBarTest/ControllerBase/c_UMG_ProgressBarTest_Main_Base")
local LOG_PREFIX = "[ProgressBarTest]"
local CURSOR_OWNER = "ProgressBarTest"
local MAX_LOG_LINES = 10

function c_UMG_ProgressBarTest_Main:OnInitialize()
  self.DelegateHandles = {}
  self.EventLog = {}
  self.EventSequence = 0
  self.TimerCompleteCount = 0
end

function c_UMG_ProgressBarTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, CURSOR_OWNER)
  self:_Reset()
  self:_BindDelegates()
end

function c_UMG_ProgressBarTest_Main:OnHidden()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_ProgressBarTest_Main:OnUnInitialize()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_ProgressBarTest_Main:_GetProgress()
  return self.WidgetBP and self.WidgetBP.SPShapeProgressBar_57
end

function c_UMG_ProgressBarTest_Main:_SetText(Name, Value)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if Widget then
    Widget:SetText(Value)
  end
end

function c_UMG_ProgressBarTest_Main:_BindMulticast(Delegate, Callback)
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Delegate, self, Callback)
  if Handle then
    self.DelegateHandles[#self.DelegateHandles + 1] = Handle
  end
end

function c_UMG_ProgressBarTest_Main:_BindButton(Name, Callback)
  local Button = self.WidgetBP and self.WidgetBP[Name]
  if Button then
    self:_BindMulticast(Button.OnClicked, Callback)
  end
end

function c_UMG_ProgressBarTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  self:_BindButton("Button_Set25", self._OnSet25)
  self:_BindButton("Button_Set50", self._OnSet50)
  self:_BindButton("Button_Set75", self._OnSet75)
  self:_BindButton("Button_StartTimer", self._OnStartTimer)
  self:_BindButton("Button_StopTimer", self._OnStopTimer)
  self:_BindButton("Button_Reset", self._OnReset)
  local Progress = self:_GetProgress()
  if Progress then
    self:_BindMulticast(Progress.OnTimerCompleted, self._OnTimerCompleted)
  end
end

function c_UMG_ProgressBarTest_Main:_UnbindDelegates()
  for _, Handle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.DelegateHandles = {}
end

function c_UMG_ProgressBarTest_Main:_AppendLog(Label)
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %s", self.EventSequence, Label)
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self:_SetText("Text_ProgressLatest", "LATEST  \226\128\162  " .. Line)
  self:_SetText("Text_ProgressLog", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
end

function c_UMG_ProgressBarTest_Main:_Refresh(Status)
  local Progress = self:_GetProgress()
  local Percent = Progress and Progress.Percent or 0
  local bRunning = Progress and Progress:IsTimerRunning() or false
  self:_SetText("TextBlock_Desc1", string.format("PROGRESS  \226\128\162  %.0f%%", Percent * 100))
  self:_SetText("Text_ProgressStatus", string.format("STATE  \226\128\162  %s  |  %.0f%%  |  completed %d", Status or bRunning and "running" or "idle", Percent * 100, self.TimerCompleteCount))
end

function c_UMG_ProgressBarTest_Main:_SetPercent(Percent, Label)
  local Progress = self:_GetProgress()
  if not Progress then
    return
  end
  Progress:StopTimer()
  Progress:SetPercent(Percent)
  self:_Refresh("manual")
  self:_AppendLog(Label)
end

function c_UMG_ProgressBarTest_Main:_Reset()
  local Progress = self:_GetProgress()
  if Progress then
    Progress:StopTimer()
    Progress:SetPercent(0)
  end
  self.EventLog = {}
  self.EventSequence = 0
  self.TimerCompleteCount = 0
  self:_SetText("Text_ProgressLatest", "LATEST  \226\128\162  ready")
  self:_SetText("Text_ProgressLog", [[
EVENT LOG
No events yet.]])
  self:_Refresh("idle")
end

function c_UMG_ProgressBarTest_Main:_OnSet25(DelegateID)
  self:_SetPercent(0.25, "SET 25%")
end

function c_UMG_ProgressBarTest_Main:_OnSet50(DelegateID)
  self:_SetPercent(0.5, "SET 50%")
end

function c_UMG_ProgressBarTest_Main:_OnSet75(DelegateID)
  self:_SetPercent(0.75, "SET 75%")
end

function c_UMG_ProgressBarTest_Main:_OnStartTimer(DelegateID)
  local Progress = self:_GetProgress()
  if not Progress then
    return
  end
  Progress:StartTimer(2.0)
  self:_Refresh("running 2 sec")
  self:_AppendLog("TIMER START 2.0s")
end

function c_UMG_ProgressBarTest_Main:_OnStopTimer(DelegateID)
  local Progress = self:_GetProgress()
  if Progress then
    Progress:StopTimer()
  end
  self:_Refresh("stopped")
  self:_AppendLog("TIMER STOP")
end

function c_UMG_ProgressBarTest_Main:_OnReset(DelegateID)
  self:_Reset()
  self:_AppendLog("RESET")
end

function c_UMG_ProgressBarTest_Main:_OnTimerCompleted(DelegateID)
  self.TimerCompleteCount = self.TimerCompleteCount + 1
  self:_Refresh("completed")
  self:_AppendLog("TIMER COMPLETED")
end

return c_UMG_ProgressBarTest_Main
