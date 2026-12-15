local SM_Common_GameDungeonSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GameDungeonSettlementUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameDungeonSettlementUI/SMC_Common_GameDungeonSettlementUI"):New()
SM_Common_GameDungeonSettlementUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameDungeonSettlementUI/SL_Common_GameDungeonSettlementUI"):New()

function SM_Common_GameDungeonSettlementUI:OnInitialize(MainModuleConfig)
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
end

function SM_Common_GameDungeonSettlementUI:OnUnInitialize()
end

function SM_Common_GameDungeonSettlementUI:ReqOpenRepeatableDungeons(DungeonID)
  local CurDungeonID = DungeonID
  if not DungeonID then
    local DungeonSettlementDataSys = self:GetSubModuleSystem("GameDungeonSettlementData")
    if DungeonSettlementDataSys then
      CurDungeonID = DungeonSettlementDataSys:GetCurDungeonID()
    else
      _SP.Logger.LogError("SM_Common_GameDungeonSettlementUI:ReqOpenRepeatableDungeons DungeonSettlementDataSys is nil pls check")
    end
  end
  if self.RepeatableDungeonSystemModule then
    self.RepeatableDungeonSystemModule:ReqEnterDungeon(CurDungeonID)
  end
end

return SM_Common_GameDungeonSettlementUI
