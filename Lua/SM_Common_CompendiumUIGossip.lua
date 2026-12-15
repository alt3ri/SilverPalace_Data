local SM_Common_CompendiumUIGossip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CompendiumUIGossip.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIGossip/SMC_Common_CompendiumUIGossip"):New()
SM_Common_CompendiumUIGossip.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIGossip/SL_Common_CompendiumUIGossip"):New()

function SM_Common_CompendiumUIGossip:OnInitialize(MainModuleConfig)
  local GossipSystemFunction = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIGossip
  if nil == GossipSystemFunction then
    self.HandleProxy = nil
    return
  end
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = GossipSystemFunction,
    WidgetName = "UMG_CompendiumUI_Gossip"
  })
end

function SM_Common_CompendiumUIGossip:OnUnInitialize()
end

function SM_Common_CompendiumUIGossip:OnLoadIconFinish(TextureList, IconPaths)
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function SM_Common_CompendiumUIGossip:OnSystemFunctionConstruct(Params, WaitingList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.SubModuleName)
  self:InitAsyncLoadAsset(WaitingList)
end

function SM_Common_CompendiumUIGossip:OnSystemFunctionActive(Params, SystemFunctionType)
  local SwitcherParams = Params and Params.SwitcherParams or nil
  local CompendiumID = SwitcherParams and SwitcherParams.CompendiumID or nil
  local GossipSystem = self:GetSubModuleSystem("CompendiumUIGossipSystem")
  if GossipSystem then
    GossipSystem:SetPriorityCompendiumID(CompendiumID)
    GossipSystem:BuildGossipViewDataList()
    self:OpenWidget("UMG_CompendiumUI_Gossip")
  end
end

function SM_Common_CompendiumUIGossip:InitAsyncLoadAsset(WaitingList)
  local ToBeLoadedAssets = self:_GetToBeLoadedAssets()
  if _SP.SPUtil.CountTableNum(ToBeLoadedAssets) > 0 then
    self.IconLoader:LoadIconList(ToBeLoadedAssets, self, self.OnLoadIconFinish, ToBeLoadedAssets)
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubModuleName .. "_LoadIcons")
  end
end

function SM_Common_CompendiumUIGossip:_GetToBeLoadedAssets()
  local ToBeLoadedAssets = {}
  local CompendiumUIInformationTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CompendiumUIInformation) or {}
  for _, CompendiumUIInformation in pairs(CompendiumUIInformationTable) do
    ToBeLoadedAssets[#ToBeLoadedAssets + 1] = CompendiumUIInformation.IconPath
  end
  return ToBeLoadedAssets
end

return SM_Common_CompendiumUIGossip
