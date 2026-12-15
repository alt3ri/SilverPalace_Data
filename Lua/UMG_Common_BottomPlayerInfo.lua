local UMG_Common_BottomPlayerInfo = UnLua.Class()

function UMG_Common_BottomPlayerInfo:Initialize()
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
end

function UMG_Common_BottomPlayerInfo:OnShow()
  local cppUtil = _SP.CPPUtil
  if cppUtil.IsEarlyAccess() or cppUtil.IsCE() then
    self.Txt_TestTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.Txt_TestTips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function UMG_Common_BottomPlayerInfo:OnDestroy()
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
  self:SetCoreTick(false)
end

function UMG_Common_BottomPlayerInfo:OnLanguageChanged()
  local cppUtil = _SP.CPPUtil
  if cppUtil.IsEarlyAccess() or cppUtil.IsCE() then
    self.Txt_TestTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000100037))
    self.Txt_TestTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.Txt_TestTips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function UMG_Common_BottomPlayerInfo:SetUserID(InUserID)
  if nil == InUserID or "" == InUserID then
    self:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetCoreTick(false)
    return
  end
  self:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Txt_UIDContent:SetText(InUserID)
  self:OnLanguageChanged()
  self:SetCoreTick(true)
end

function UMG_Common_BottomPlayerInfo:SetCoreTick(IsTick)
  if IsTick then
    if self.CoreTickHandle == nil then
      self:UpdateServerLatencyMs()
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
      self.TickTime = 0
    end
  elseif self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function UMG_Common_BottomPlayerInfo:OnCoreTick(DeltaTime)
  if self.TickTime < 1 then
    self.TickTime = self.TickTime + DeltaTime
    return
  end
  self.TickTime = self.TickTime - 1
  self:UpdateServerLatencyMs()
end

function UMG_Common_BottomPlayerInfo:UpdateServerLatencyMs()
  local ServerLatencyMs = _SP.NetWork:GetServerLatencyMs()
  if nil == ServerLatencyMs or ServerLatencyMs < 0 or ServerLatencyMs > 999 then
    ServerLatencyMs = 999
  end
  local LatencyType = 2
  local TextName = "Text_Signal_Red"
  if ServerLatencyMs <= 99 then
    LatencyType = 0
    TextName = "Text_Signal_Green"
  elseif ServerLatencyMs < 200 then
    LatencyType = 1
    TextName = "Text_Signal_Yellow"
  end
  self.WidgetSwitcher_Signal:SetActiveWidgetIndex(LatencyType)
  self[TextName]:SetText(ServerLatencyMs .. "ms")
end

return UMG_Common_BottomPlayerInfo
