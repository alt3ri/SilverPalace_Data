local s_CSM_BRUI_BattleRadarUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BRUI_BattleRadarUI:OnConstruct(waitingList)
end

function s_CSM_BRUI_BattleRadarUI:OnInitialize(waitingList)
  self.MiniMapController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BattleRadarUI_MiniMap")
  if not self.MiniMapController then
    _SP.Logger.LogError("s_CSM_BRUI_BattleRadarUI:OnInitialize MiniMapController is nil")
    return
  end
  self.WaitingList = waitingList
  self.WaitingHandle = waitingList:RegisterWaitingList("BattleRadarUIInit")
end

function s_CSM_BRUI_BattleRadarUI:OnCoreTick(DeltaTime)
  if self.WaitingHandle then
    self.WaitingHandle:OnWaitingOver()
    self.WaitingHandle = nil
    self:HandleBattleRadarUIData(self.WaitingList)
  end
  if self.MiniMapController then
    self.MiniMapController:UpdateMap(DeltaTime)
  end
end

function s_CSM_BRUI_BattleRadarUI:HandleBattleRadarUIData(WaitingList)
  if not self.MiniMapController then
    return
  end
  self.MiniMapController:InitAndLoadMapData(WaitingList)
end

function s_CSM_BRUI_BattleRadarUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_BRUI_BattleRadarUI:OnActive()
end

function s_CSM_BRUI_BattleRadarUI:OnClear(waitingList)
end

function s_CSM_BRUI_BattleRadarUI:OnUnInitialize()
end

return s_CSM_BRUI_BattleRadarUI
