local c_UMG_ActivityAbyssGlimpse_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityAbyssGlimpse_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_1_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Num_CP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_INC_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Num_CP_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_INC_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Widget_Rewards_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Panel_Brainstorm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_ActivityAbyssGlimpse_Main:InitData()
  self.AbyssGlimpseUISystem = self:GetSubModuleSystem("AbyssGlimpseUISystem")
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  if not self.TitleController then
    _SP.Logger.LogError("c_UMG_ActivityAbyssGlimpse_Main:OnInitialize TitleController is nil")
    return
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.RewardController = PlatformUIModule:GetWidgetController("Activity_Reward", self.WidgetBP.UMG_Common_Reward)
  end
  if self.RewardController and self.RewardController.RegisterOnRewardClicked then
    self.BindIDOnCommonRewardClicked = self.RewardController:RegisterOnRewardClicked(self, self.OnCommonRewardClicked)
  end
  self.UnlockTipsController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_UnlockTips)
  if not self.UnlockTipsController then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGlimpse_Main:OnInitialize() UnlockTipsController is nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_1_Text", 1880000104)
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_2_Text", 1880000105)
end

function c_UMG_ActivityAbyssGlimpse_Main:OnUnInitialize()
  self:_UnregisterAbyssReadyRefresh()
  self:_UnRegisterGoButtonRedDot()
  self:ClearTimerAndTick()
end

function c_UMG_ActivityAbyssGlimpse_Main:OnShow()
  self:InitData()
  self:_RegisterAbyssReadyRefresh()
  self:_RegisterGoButtonRedDot()
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if not ActivitySubModule then
    return
  end
  ActivitySubModule:OnOtherActivitySubSystemActive(0, self, true)
  self:UpdateInfo(true)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText", 1000001025)
  self.WidgetBP.UMG_Common_Btn.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Top\"/>")
  self.WidgetBP.UMG_Common_Btn:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1030000106)))
  local args = {
    WidgetBP = self.WidgetBP.UMG_Bg,
    AnimationName = "Common_Loop",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      NumLoopsToPlay = 0
    }
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_ActivityAbyssGlimpse_Main:_RegisterAbyssReadyRefresh()
  self:_UnregisterAbyssReadyRefresh()
  local UISystem = self.AbyssGlimpseUISystem
  if UISystem and UISystem.OnAbyssDataReadyRefreshDelegate then
    self._AbyssReadyRefreshSource = UISystem.OnAbyssDataReadyRefreshDelegate
    self._AbyssReadyRefreshBindID = self._AbyssReadyRefreshSource:Register(self, self._OnAbyssReadyRefresh)
  end
end

function c_UMG_ActivityAbyssGlimpse_Main:_UnregisterAbyssReadyRefresh()
  if self._AbyssReadyRefreshBindID and self._AbyssReadyRefreshSource then
    local Delegate = self._AbyssReadyRefreshSource
    if Delegate.BindInfo and Delegate.BindInfo[self._AbyssReadyRefreshBindID] then
      Delegate:UnRegister(self._AbyssReadyRefreshBindID)
    end
  end
  self._AbyssReadyRefreshBindID = nil
  self._AbyssReadyRefreshSource = nil
end

function c_UMG_ActivityAbyssGlimpse_Main:_OnAbyssReadyRefresh()
  self:UpdateInfo(false)
end

function c_UMG_ActivityAbyssGlimpse_Main:_RegisterGoButtonRedDot()
  self:_UnRegisterGoButtonRedDot()
  local ActivityID = self.AbyssGlimpseUISystem and self.AbyssGlimpseUISystem:GetActivityID()
  local GoButton = self.WidgetBP and self.WidgetBP.UMG_Common_Btn
  local RedDotWidget = GoButton and GoButton.UMG_Common_RedDot
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule or type(ActivityID) ~= "number" or ActivityID <= 0 or not RedDotWidget then
    return
  end
  self._RedDotUIModule = RedDotUIModule
  self._GoButtonRedDotRegisterID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityAbyssGlimpse_Shadow_Rotation, RedDotWidget, ActivityID)
end

function c_UMG_ActivityAbyssGlimpse_Main:_UnRegisterGoButtonRedDot()
  if self._GoButtonRedDotRegisterID and self._RedDotUIModule then
    self._RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._GoButtonRedDotRegisterID)
  end
  self._GoButtonRedDotRegisterID = nil
  self._RedDotUIModule = nil
end

function c_UMG_ActivityAbyssGlimpse_Main:BindAndEnableTimer()
  self.CheckActivityExpiredInterval = 1.0
  if not self.TimerCheckActivity then
    self.TimerCheckActivity = _SP.DeclarationUtil.LuaTimerEvent()
    self.TimerCheckActivity:Bind(self, self.OnCheckUpdateActivityTime)
  end
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  if self.TimerCheckActivity and not self.TimerCheckActivity:IsStart() then
    self.TimerCheckActivity:Start(true, self.CheckActivityExpiredInterval)
  end
end

function c_UMG_ActivityAbyssGlimpse_Main:OnCheckUpdateActivityTime()
  if not self.EndTime then
    return
  end
  local RemainTime, IsExpire = self:GetShortCountdownText()
  if IsExpire then
    self.WidgetBinding.Panel_Brainstorm_Visibility = UE.ESlateVisibility.Collapsed
    self:ClearTimerAndTick()
    self:UpdateProgress()
  else
    self.WidgetBinding.Text_Time_Text = RemainTime or ""
  end
end

function c_UMG_ActivityAbyssGlimpse_Main:UpdateInfo(bOnShow)
  if not bOnShow and not self.bIsShow then
    _SP.Logger.Log("[c_UMG_ActivityAbyssGlimpse_Main] UpdateInfo IgnoreHiddenResponse")
    return
  end
  local ActivityInfo = self.AbyssGlimpseUISystem:GetActivityInfo()
  if not ActivityInfo then
    return
  end
  if self.TitleController then
    local TitleId = ActivityInfo.Title
    local DescId = ActivityInfo.Desc
    local StartTime = ActivityInfo and ActivityInfo.StartTime or 0
    local EndTime = ActivityInfo and ActivityInfo.EndTime or 0
    self.TitleController:SetContent(TitleId, DescId, StartTime, EndTime, false)
  end
  if self.RewardController then
    local RewardList = self.AbyssGlimpseUISystem:GetRewardPreviewList()
    self.RewardController:SetRewardData(RewardList, nil, 1)
  end
  self:UpdateActivityLockStateInfo()
  self:UpdateProgress()
end

function c_UMG_ActivityAbyssGlimpse_Main:UpdateProgress()
  local AbyssDataReady = self.AbyssGlimpseUISystem:IsAbyssDataReady()
  local CurrPermanentProgress, MaxPermanentProgress = self.AbyssGlimpseUISystem:GetPermanentProgress()
  self.WidgetBinding.Text_Num_CP_Text = tostring(CurrPermanentProgress) .. "/"
  self.WidgetBinding.Text_Num_INC_Text = tostring(MaxPermanentProgress)
  local CurrRotationProgress, MaxRotationProgress = self.AbyssGlimpseUISystem:GetRotationProgress()
  self.WidgetBinding.Text_Num_CP_1_Text = tostring(CurrRotationProgress) .. "/"
  self.WidgetBinding.Text_Num_INC_1_Text = tostring(MaxRotationProgress)
  if not AbyssDataReady then
    self.EndTime = nil
    self.WidgetBinding.Text_Time_Text = ""
    self.WidgetBinding.Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.Panel_Brainstorm_Visibility = UE.ESlateVisibility.Collapsed
    self:ClearTimerAndTick()
    return
  end
  self.EndTime = self.AbyssGlimpseUISystem:GetRotationEndTime()
  local RemainTime, IsExpire = self:GetShortCountdownText()
  if CurrRotationProgress < 0 or IsExpire then
    self.WidgetBinding.Switch_ActiveWidgetIndex = 0
    self.WidgetBinding.Panel_Brainstorm_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Text_Time_Text = ""
    self:ClearTimerAndTick()
    _SP.Logger.Log("c_UMG_ActivityAbyssGlimpse_Main:UpdateProgress End Rotation Abyss")
  else
    self.WidgetBinding.Panel_Brainstorm_Visibility = UE.ESlateVisibility.HitTestInvisible
    self.WidgetBinding.Switch_ActiveWidgetIndex = 1
    self.WidgetBinding.Text_Time_Text = RemainTime or ""
    self:BindAndEnableTimer()
  end
end

function c_UMG_ActivityAbyssGlimpse_Main:UpdateActivityLockStateInfo()
  if self.UnlockTipsController then
    local ActivityID = self.AbyssGlimpseUISystem:GetActivityID()
    self.UnlockTipsController:SetUnlockTipsData(ActivityID, true)
    local UnlockState = self.UnlockTipsController:CheckUnlockState()
    if UnlockState and UnlockState >= 3 then
      self.WidgetBinding.Widget_Rewards_ActiveWidgetIndex = 0
      self.WidgetBinding.Switch_1_ActiveWidgetIndex = 0
    else
      self.WidgetBinding.Widget_Rewards_ActiveWidgetIndex = 1
      self.WidgetBinding.Switch_1_ActiveWidgetIndex = 1
    end
  end
end

function c_UMG_ActivityAbyssGlimpse_Main:OnHidden()
  self:_UnregisterAbyssReadyRefresh()
  self:_UnRegisterGoButtonRedDot()
  if self.TitleController then
    self.TitleController = nil
  end
  if self.RewardController then
    if self.BindIDOnCommonRewardClicked and self.RewardController.UnRegisterOnRewardClicked then
      self.RewardController:UnRegisterOnRewardClicked(self.BindIDOnCommonRewardClicked)
      self.BindIDOnCommonRewardClicked = nil
    end
    self.RewardController:Release()
    self.RewardController = nil
  end
  self:ClearTimerAndTick()
  self:StopUserWidgetAnimation(self.WidgetBP.UMG_Bg, "Common_Loop")
end

function c_UMG_ActivityAbyssGlimpse_Main:ClearTimerAndTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if nil ~= self.TimerCheckActivity then
    self.TimerCheckActivity:UnBind()
    self.TimerCheckActivity:Reset()
    self.TimerCheckActivity = nil
  end
end

function c_UMG_ActivityAbyssGlimpse_Main:OnCommonRewardClicked(Index)
end

function c_UMG_ActivityAbyssGlimpse_Main:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  self.AbyssGlimpseUISystem:ExecuteJump()
end

function c_UMG_ActivityAbyssGlimpse_Main:GetShortCountdownText()
  if not self.EndTime then
    return nil, true
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return nil, false
  end
  local CurrentTimestamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local TotalSeconds = self.EndTime - CurrentTimestamp
  if TotalSeconds <= 0 then
    return nil, true
  end
  _SP.Logger.Log(string.format("c_UMG_ActivityAbyssGlimpse_Main:GetShortCountdownText TotalSeconds:%d", TotalSeconds))
  local Days = math.floor(TotalSeconds / 86400)
  local Hours = math.floor(TotalSeconds % 86400 / 3600)
  local Minutes = math.floor(TotalSeconds % 3600 / 60)
  local Seconds = TotalSeconds % 60
  local Result = ""
  if Days > 0 then
    Result = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700244), Days, Hours)
  elseif Hours > 0 then
    Result = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700245), Hours, Minutes)
  elseif Minutes > 0 then
    Result = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700246), Minutes, Seconds)
  else
    Result = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700247), Seconds)
  end
  return Result, false
end

function c_UMG_ActivityAbyssGlimpse_Main:OnCoreTick(DeltaTime)
  if self.TimerCheckActivity and self.TimerCheckActivity:IsStart() then
    self.TimerCheckActivity:TickEvent(DeltaTime)
  end
end

return c_UMG_ActivityAbyssGlimpse_Main
