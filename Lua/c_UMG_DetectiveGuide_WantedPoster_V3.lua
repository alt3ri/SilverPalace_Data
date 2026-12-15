local c_UMG_DetectiveGuide_WantedPoster_V3 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local WeeklyPointIcon = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Hotel/T_Hotel_Img_PointsLevel.T_Hotel_Img_PointsLevel"
local WantedPosterID = 1001
local RequestActitiyWantedPosterID = 101

function c_UMG_DetectiveGuide_WantedPoster_V3:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.DetectiveGuideWPSystem = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideWantedPoster")
  self.RedDotWidgetRegisterIDs = {}
  self.BindHandles = {}
  self.BindHandles.Items = {}
  self.BindHandles.Initialized = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Rogue.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.BindHandles.Released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Rogue.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBP.UniFallView_Rogue:BP_SetListItems(2)
  self.RedDotUIModule = _SP.ModuleManager:GetSubModule("RedDotUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.MultiRewardActivityData = nil
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  self.OnMultiRewardActivityDataBindID = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  self.MultiRewardActivityModule:RequestMultiRewardActivityData(_SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted, RequestActitiyWantedPosterID)
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnUnInitialize()
  self:UnregisterWantedPosterEntryRedDot()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindHandles.Items) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindHandles.Items = {}
  if self.BindHandles.Initialized then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandles.Initialized)
  end
  self.BindHandles.Initialized = nil
  if self.BindHandles.Released then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandles.Released)
  end
  self.BindHandles.Released = nil
  if self.OnMultiRewardActivityDataBindID then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.OnMultiRewardActivityDataBindID)
  end
  self.OnMultiRewardActivityDataBindID = nil
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnShow()
  self.MultiRewardActivityData = self.MultiRewardActivityModule:GetMultiRewardActivityData(_SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted, RequestActitiyWantedPosterID)
  self:UpdateActivityTips()
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnHidden()
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnEntryInitialized(DeleID, Index, Widget)
  if Index == self.WidgetBP.UniFallView_Rogue:GetEntryListNum() - 1 then
    Widget.Panel_Rogue:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget.Panel_Next:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Text_LogoTitle:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1910000052))
  Widget.Text_Title_1:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1910000150))
  if self.DetectiveGuideWPSystem and self.DetectiveGuideWPSystem:IsWeeklyPointsUnlock() then
    Widget.WantedPoster_weekly:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local CurPoints, MaxPoints = self.DetectiveGuideWPSystem:GetWeeklyPointsInfo()
    Widget.WantedPoster_weekly.Text_WeekNow:SetText(CurPoints or 0)
    Widget.WantedPoster_weekly.Text_WeekAll:SetText("/" .. (MaxPoints or 0))
    Widget.WantedPoster_weekly.Text_WeekTitle:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1910000365))
  else
    Widget.WantedPoster_weekly:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local BattlePass = self:GetOtherSubModule("BattlePass")
  if not BattlePass then
    return
  end
  local UserLevel = BattlePass:GetBattlePassLevel(WantedPosterID)
  local CurrentExp = BattlePass:GetBattlePassLevelExp(WantedPosterID)
  local RequiredExp = BattlePass:GetBattlePassLevelTotalExp(WantedPosterID)
  local MaxLevel = BattlePass:GetBattlePassMaxLevel(WantedPosterID)
  local BarRatio = self.SafeDiv(CurrentExp, RequiredExp)
  if UserLevel == MaxLevel then
    BarRatio = 1
    Widget.Text_LevelNum:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1910000163))
  else
    Widget.Text_LevelNum:SetText(CurrentExp .. "/" .. RequiredExp)
  end
  Widget.PB_Level:SetPercent(BarRatio)
  Widget.Text_Level:SetText(UserLevel)
  Index = Index + 1
  self.BindHandles.Items[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Level.OnClicked, self, self.OnClick_BtnJump, Index)
  if self.RedDotUIModule then
    local RedDotWidgetRegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DetectiveGuide_WantedPoster_Entry, Widget.WantedPoster_weekly.UMG_Common_RedDot)
    table.insert(self.RedDotWidgetRegisterIDs, RedDotWidgetRegisterID)
  end
  Widget.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.MultiRewardActivityData then
    Widget.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ShowStr = _SP.FormatMultiRewardActivityTips(self.MultiRewardActivityData.CountType, self.MultiRewardActivityData.RemainCount, self.MultiRewardActivityData.Count)
    Widget.Umg_MultipleReward.Text_Limited:SetText(ShowStr)
  end
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnEntryReleased(DeleID, Index, Widget)
  self:UnregisterWantedPosterEntryRedDot()
end

function c_UMG_DetectiveGuide_WantedPoster_V3:UnregisterWantedPosterEntryRedDot()
  for _, RedDotWidgetRegisterID in pairs(self.RedDotWidgetRegisterIDs) do
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotWidgetRegisterID)
    end
  end
  self.RedDotWidgetRegisterIDs = {}
end

function c_UMG_DetectiveGuide_WantedPoster_V3:BindEvent_UniFallView_Rogue_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  Widget.Text_Next:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1890000142))
  self:InitCountDown(Widget)
end

function c_UMG_DetectiveGuide_WantedPoster_V3:BindEvent_UniFallView_Rogue_BP_OnEntryReleased(Index, Widget, EntryControllerID)
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnClick_BtnJump(Index)
  local tranSystemModule = self:GetOtherSubModule("TransmitSystem")
  if tranSystemModule then
    tranSystemModule:TransmitByID(self.ParentSubModule.SubModuleConfig.WantedPosterNPCID)
  end
end

function c_UMG_DetectiveGuide_WantedPoster_V3.SafeDiv(a, b)
  if not b or 0 == b then
    return 0
  end
  return a / b
end

function c_UMG_DetectiveGuide_WantedPoster_V3:InitCountDown(Widget)
  local WPEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  local WantedGroup = self.ParentSubModule.SubModuleConfig.WantedPosterGroupID
  local starttime, endtime = WPEnterModule:GetWPSeasonTime(WantedGroup)
  if not Widget.UMG_Common_Countdown then
    return
  end
  local CountdownController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget.UMG_Common_Countdown)
  if not CountdownController then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_WantedPoster_V3:InitCountDown() CountdownController is nil")
    return
  end
  CountdownController:SetTime(starttime, endtime)
end

function c_UMG_DetectiveGuide_WantedPoster_V3:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if not MultiRewardActivityPlayType or MultiRewardActivityPlayType ~= _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted then
    return
  end
  self.MultiRewardActivityData = self.MultiRewardActivityModule:GetMultiRewardActivityData(MultiRewardActivityPlayType, TargetID)
  self:UpdateActivityTips()
end

function c_UMG_DetectiveGuide_WantedPoster_V3:UpdateActivityTips()
  local Widget = self.WidgetBP.UniFallView_Rogue:GetEntryWidgetFromItem(0)
  if not Widget then
    return
  end
  Widget.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.MultiRewardActivityData then
    return
  end
  Widget.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowStr = _SP.FormatMultiRewardActivityTips(self.MultiRewardActivityData.CountType, self.MultiRewardActivityData.RemainCount, self.MultiRewardActivityData.Count)
  Widget.Umg_MultipleReward.Text_Limited:SetText(ShowStr)
end

return c_UMG_DetectiveGuide_WantedPoster_V3
