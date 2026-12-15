local SM_Common_BagShow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_BagShow.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Bag/SMC_Common_BagShow"):New()
SM_Common_BagShow.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Bag/SL_Common_BagShow"):New()
local PreloadRegisterId = "SM_Common_BagShow_Textures"

function SM_Common_BagShow:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BagShow,
    AudioID = 0,
    WidgetName = "UMG_BagMain"
  })
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "BagModule")
end

function SM_Common_BagShow:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_BagShow:NeedAutoTickSystem()
  return true
end

function SM_Common_BagShow:StartLoadAsset(MainModuleConfig, SubModulePath, WaitingList)
end

function SM_Common_BagShow:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function SM_Common_BagShow:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  if self.SwitcherHandle.SwitcherParams.MainHUD_BagShow then
    local SwitchParams = self.SwitcherHandle.SwitcherParams.MainHUD_BagShow
    self.SubSystems.BagShow:OnSetCurSubIndex(SwitchParams.CurSubIndex)
    self.SubSystems.BagShow:RestoreMainFilterType(SwitchParams.FilterType)
    self.SubSystems.BagShow:RestoreSelectedItemId(SwitchParams.ItemID)
  elseif Params.ActiveParams.SystemJump and Params.ActiveParams.SystemJump.IntArgs and Params.ActiveParams.SystemJump.IntArgs[1] then
    self.SubSystems.BagShow:RestoreMainFilterType(Params.ActiveParams.SystemJump.IntArgs[1])
  end
  self:OpenWidget("UMG_BagMain")
  self.SubSystems.BagShow:TrackDataReport_Bag_BagEnter({})
end

function SM_Common_BagShow:OnSystemFunctionUpdate(Params)
  if Params.ActiveParams.SystemJump and Params.ActiveParams.SystemJump.IntArgs and Params.ActiveParams.SystemJump.IntArgs[1] then
    local filterID = Params.ActiveParams.SystemJump.IntArgs[1]
    self.SubSystems.BagShow:UpdateCurFilterTypeTab(filterID)
  end
end

function SM_Common_BagShow:SetSwitcherParams(curFilter)
  self.SwitcherHandle:SetSwitcherParams("MainHUD_BagShow", curFilter)
end

function SM_Common_BagShow:OnSubModuleActive(WaitingList)
end

function SM_Common_BagShow:OnAsyncLoadEnd(delegateId, LoadedObject)
  if self.preLoadMap[delegateId] == "Bag" then
    table.insert(self.activityButtons, {
      texture = LoadedObject,
      callBack = function()
        _SP.ModuleManager:StartSwitchSubModuleGroup("BagShow", {
          "CommonUI",
          "CharacterShow"
        })
      end,
      showTbl = {
        [UE.EWorldState.EWS_Normal] = 1
      },
      idx = 1
    })
  end
  self.preLoadMap[delegateId] = nil
  if nil == next(self.preLoadMap) then
    self.WaitingList_SubModuleLoader:OnWaitingCountDown(PreloadRegisterId)
  end
end

function SM_Common_BagShow:OnSubModuleClear(WaitingList)
end

function SM_Common_BagShow:GetCurrentCharacterData()
  return self.SubSystems.BagShow:GetCurrentCharacterData()
end

function SM_Common_BagShow:OpenItemUsePopup(ItemData)
  self.SubSystems.BagShow:OpenItemUsePopup(ItemData)
end

return SM_Common_BagShow
