local SM_Common_LevelDetailInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LevelDetailInfo.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LevelDetailInfo/SMC_Common_LevelDetailInfo"):New()
SM_Common_LevelDetailInfo.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LevelDetailInfo/SL_Common_LevelDetailInfo"):New()

function SM_Common_LevelDetailInfo:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.LevelDetailInfo)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnload)
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_Common_LevelDetailInfo:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionLoad()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_Common_LevelDetailInfo:OnSystemFunctionLoad(Params, WaitingList)
end

function SM_Common_LevelDetailInfo:OnSystemFunctionUnload(Params)
  _SP.Logger.Log("SM_Common_LevelDetailInfo: OnSystemFunctionUnload")
end

function SM_Common_LevelDetailInfo:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local LevelDetailInfoSystem = self:GetSubModuleSystem("LevelDetailInfo")
  local ActiveParams = Params.ActiveParams
  if ActiveParams and ActiveParams.LevelDetailInfo then
    local LevelDetailTranID = ActiveParams.LevelDetailInfo.LevelDetailTitleTranID
    local LevelDetailTransArgList = ActiveParams.LevelDetailInfo.LevelDetailDescList
    local MonsterIDList = ActiveParams.LevelDetailInfo.MonsterIDList
    local MonsterLevelList = ActiveParams.LevelDetailInfo.MonsterLevelList
    local entryID = ActiveParams.LevelDetailInfo.WPEntryID
    LevelDetailInfoSystem:SetLevelDetailInfo(LevelDetailTranID, LevelDetailTransArgList, MonsterIDList, MonsterLevelList, entryID)
    LevelDetailInfoSystem:SetOnlyFixPage(ActiveParams.LevelDetailInfo.FixPageIndex)
    LevelDetailInfoSystem:SetOnlyFixTitle(ActiveParams.LevelDetailInfo.TileTransID)
  end
  self:OpenWidget("UMG_LevelDetailsInfo")
end

function SM_Common_LevelDetailInfo:OnSystemFunctionDeActive(Params)
  self:CloseWidget("UMG_LevelDetailsInfo")
  _SP.Logger.Log("SM_Common_LevelDetailInfo: OnSystemFunctionDeActive")
end

function SM_Common_LevelDetailInfo:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_LevelDetailInfo:OnSystemFunctionConstruct(Params, WaitingList)
end

return SM_Common_LevelDetailInfo
