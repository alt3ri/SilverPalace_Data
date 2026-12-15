local Resource = require("Global.GlobalSystem.VersionSystem.Resource")
local SM_Common_WantedPosterSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_WantedPosterSettlementUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterSettlementUI/SMC_Common_WantedPosterSettlementUI"):New()
SM_Common_WantedPosterSettlementUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterSettlementUI/SL_Common_WantedPosterSettlementUI"):New()

function SM_Common_WantedPosterSettlementUI:OnInitialize(MainModuleConfig)
  self.SettlementUISystem = self:GetSubModuleSystem("WantedPosterSettlementUI")
  self.SettlementHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterSettlement)
  if self.SettlementHandle then
    self.SettlementHandle:RegisterOnSystemFunctionActive(self, self.OnSettlementActive)
    self.SettlementHandle:RegisterOnSystemFunctionDeActive(self, self.OnSettlementDeActive)
  end
  self.SecondHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterSecondComfirm)
  if self.SecondHandle then
    self.SecondHandle:RegisterOnSystemFunctionActive(self, self.OnSettlementSceondComfirmActive)
    self.SecondHandle:RegisterOnSystemFunctionDeActive(self, self.OnSettlementSceondComfirmDeActive)
  end
end

function SM_Common_WantedPosterSettlementUI:OnUnInitialize()
  if self.SettlementHandle then
    self.SettlementHandle:UnRegisterOnSystemFunctionActive()
    self.SettlementHandle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.SecondHandle then
    self.SecondHandle:UnRegisterOnSystemFunctionActive()
    self.SecondHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_Common_WantedPosterSettlementUI:OnSettlementActive(Params)
  local SettlementInfo
  self.bIsDebugMode = false
  if Params.ActiveParams.Debug then
    SettlementInfo = self:MakeFakeDebugData()
    self.bIsDebugMode = true
  else
    SettlementInfo = Params.ActiveParams.FinalSettlement.Settlement
  end
  self.SettlementSwitchHandle = Params.SwitcherHandle
  self.SettlementUISystem:InitData(SettlementInfo)
  local ViewModel = self:GetViewModel()
  local Settlement_Lua = ViewModel:GetWidgetLuaObject("UMG_BW_WPUI_Settlement")
  Settlement_Lua:InitSettlement(SettlementInfo)
  self:GetSubModuleSystem("WantedPosterSettlementUI"):OpenObtainItemsPopup()
  self.SettlementHandle:OnSystemFunctionActiveFinish()
end

function SM_Common_WantedPosterSettlementUI:OnSettlementDeActive()
  self:CloseWidget("UMG_BW_WPUI_Settlement")
  self.SettlementHandle:OnSystemFunctionDeActiveFinish()
end

function SM_Common_WantedPosterSettlementUI:ExitSettlement()
  if self.SettlementSwitchHandle then
    self.SettlementSwitchHandle:OnSystemExit()
    self.SettlementSwitchHandle = nil
  end
end

function SM_Common_WantedPosterSettlementUI:MakeFakeDebugData()
  local WPSettlementParam = {
    EntryID = 10101,
    AwardFirst = {},
    AwardCommon = {},
    Resource = {
      BlessIDs = {
        1037,
        1007,
        1010,
        1019,
        1031,
        1028,
        1037,
        1007,
        1010,
        1019,
        1031,
        1028,
        1037,
        1007,
        1010,
        1019,
        1031,
        1028
      },
      CoinsTotal = 0,
      BionicsIDs = {},
      RelicIDs = {
        1003,
        1016,
        1019,
        1003,
        1016,
        1019,
        1003,
        1016,
        1019,
        1003,
        1016,
        1019
      },
      Bonds = {},
      EffectIDs = {},
      Gems = {
        {ID = 101, Level = 1},
        {ID = 102, Level = 1},
        {ID = 103, Level = 1}
      }
    },
    FinishStep = 1,
    MaxStep = 2,
    UnLimitedNum = 1,
    Victory = false,
    FinishCount = 1,
    BattlePassID = 1001,
    BattlePassAddScore = 0,
    BattlePassTotalScore = 0,
    TalentPoint = 1000,
    CharacterInstIDS = {}
  }
  return WPSettlementParam
end

function SM_Common_WantedPosterSettlementUI:OnSettlementSceondComfirmActive(Params)
  self.SettlementSecondSwitchHandle = Params.SwitcherHandle
  local AwardList = self.SettlementUISystem:AnalysisReward(Params.ActiveParams.ComfirmSettlement.StepUniID, Params.ActiveParams.ComfirmSettlement.HistoryUnlimitedNum)
  if not AwardList or #AwardList <= 0 or Params.ActiveParams.ComfirmSettlement.bCanObtainReward == false then
    local PopSubModule = self:GetOtherSubModule("Popup")
    if not PopSubModule then
      _SP.Logger.LogFormat("SM_Common_WantedPosterSettlementUI:OnSettlementSceondComfirmActive PopSubModule is nil")
      return
    end
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1910000041)
    if Params.ActiveParams.ComfirmSettlement.bCanObtainReward == false then
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(1910000358)
    else
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(1910000248)
    end
    args.confirmCallBack = self.OnConfirmExitSecond
    args.cancelCallBack = self.OnCancelExitSecond
    args.luaObject = self
    PopSubModule:OnOpenDialog(args)
    self.SecondHandle:OnSystemFunctionActiveFinish()
    return
  end
  local SettlementSecond_Lua = self:GetViewModel():GetWidgetLuaObject("UMG_WPUI_SecondComfirm")
  SettlementSecond_Lua:InitData(Params.ActiveParams.ComfirmSettlement)
  self:OpenWidget("UMG_WPUI_SecondComfirm")
  self.SecondHandle:OnSystemFunctionActiveFinish()
end

function SM_Common_WantedPosterSettlementUI:OnConfirmExitSecond()
  self:ExitSecond()
  local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
  if not WantedPosterSettlement_SubModule then
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm : WantedPosterSettlement_SubModule is nil")
    return
  end
  WantedPosterSettlement_SubModule:CloseWPSettlementConfirmPopup(true)
end

function SM_Common_WantedPosterSettlementUI:OnCancelExitSecond()
  self:ExitSecond()
  local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
  if not WantedPosterSettlement_SubModule then
    _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm : WantedPosterSettlement_SubModule is nil")
    return
  end
  WantedPosterSettlement_SubModule:CloseWPSettlementConfirmPopup(false)
end

function SM_Common_WantedPosterSettlementUI:OnSettlementSceondComfirmDeActive()
  self.SecondHandle:OnSystemFunctionDeActiveFinish()
end

function SM_Common_WantedPosterSettlementUI:ExitSecond()
  if self.SettlementSecondSwitchHandle then
    self.SettlementSecondSwitchHandle:OnSystemExit()
    self.SettlementSecondSwitchHandle = nil
  end
end

return SM_Common_WantedPosterSettlementUI
