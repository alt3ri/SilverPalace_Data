local s_WP_WPCB_CreatrueBuildUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPCB_CreatrueBuildUISystem:OnConstruct(waitingList)
  self.AudioIdTab = {14291, 14073}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_WP_WPCB_CreatrueBuildUISystem:OnInitialize(waitingList)
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  self.SystemFunctionHandle = self.SystemFunctionControllerModule:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewCreatureBuild)
  self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnCreatureHandleActive)
  self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnCreatureHandleDeActive)
  local WPCreatureModule = self:GetOtherSubModule("WantedPosterCreature")
  if WPCreatureModule then
    self.MaxSlotNum = WPCreatureModule:GetCreatureMaxNum()
    local HoldCreatureList = WPCreatureModule:GetCreatureList()
    self.HoldCreatureList = {}
    for _, Info in pairs(HoldCreatureList) do
      self.HoldCreatureList[#self.HoldCreatureList + 1] = Info
    end
    table.sort(self.HoldCreatureList, function(a, b)
      return a.Priority < b.Priority
    end)
  end
end

function s_WP_WPCB_CreatrueBuildUISystem:OnInitializeNetworkData(waitingList)
end

function s_WP_WPCB_CreatrueBuildUISystem:OnActive()
end

function s_WP_WPCB_CreatrueBuildUISystem:OnClear(waitingList)
end

function s_WP_WPCB_CreatrueBuildUISystem:OnUnInitialize()
  self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
  self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
  self.SystemFunctionHandle = nil
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_WPCB_CreatrueBuildUISystem:OnCreatureHandleActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if SwitcherParams then
    self.WidgetName = SwitcherParams.WidgetName
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

function s_WP_WPCB_CreatrueBuildUISystem:OnCreatureHandleDeActive(Params)
  if self.WidgetName then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function s_WP_WPCB_CreatrueBuildUISystem:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_WP_WPCB_CreatrueBuildUISystem:GetSlotNum()
  return self.MaxSlotNum
end

function s_WP_WPCB_CreatrueBuildUISystem:GetCreatureList()
  return self.HoldCreatureList
end

return s_WP_WPCB_CreatrueBuildUISystem
