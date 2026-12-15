local c_UMG_VersionUpdate_LogoShower = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local GameSubModuleControllerBase = require(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local UIStage = require("ModuleSystem.HotUpdateUIStage")

function c_UMG_VersionUpdate_LogoShower:IsKoreanLanguage()
  local language = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  return language == _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_ko
end

function c_UMG_VersionUpdate_LogoShower:OnConstruct()
  self.OnSplashAnimTick = self.ParentSubModule.SubSystems.StartUpDev.OnSplashAnimTick:Register(self, self.OnReceiveTick)
  self.VersionUpdate = self:GetSubModuleSystem("VersionUpdate")
  self.bind = self.VersionUpdate.OnStageChanged_UI:Register(self, self.OnReceiveStages)
  self.loadHandleTable = {}
end

function c_UMG_VersionUpdate_LogoShower:GetSplashAnimationName(AnimationName)
  if not _SP.CPPUtil.IsCNRegion() and self:IsKoreanLanguage() and "Common_In" == AnimationName then
    return "Common_In_KR"
  end
  return AnimationName
end

function c_UMG_VersionUpdate_LogoShower:PlayUserWidgetAnimation(args)
  if nil == args then
    return GameSubModuleControllerBase.PlayUserWidgetAnimation(self, args)
  end
  local animationName = self:GetSplashAnimationName(args.AnimationName)
  local isSplashIn = args.AnimationName == "Common_In"
  if animationName == args.AnimationName and not isSplashIn then
    return GameSubModuleControllerBase.PlayUserWidgetAnimation(self, args)
  end
  local playArgs = {}
  for key, value in pairs(args) do
    playArgs[key] = value
  end
  playArgs.AnimationName = animationName
  local animationParams = {}
  for key, value in pairs(args.AnimationParams or {}) do
    animationParams[key] = value
  end
  animationParams.StallTimeoutSeconds = animationParams.StallTimeoutSeconds or 10
  playArgs.AnimationParams = animationParams
  return GameSubModuleControllerBase.PlayUserWidgetAnimation(self, playArgs)
end

function c_UMG_VersionUpdate_LogoShower:StopUserWidgetAnimation(WidgetBP, AnimationName)
  return GameSubModuleControllerBase.StopUserWidgetAnimation(self, WidgetBP, self:GetSplashAnimationName(AnimationName))
end

function c_UMG_VersionUpdate_LogoShower:OnInitialize()
  self:ShowAllWidgets()
  self.bSkipAnim = self.WidgetBP.bSkipAnim and _SP.IsEditor
  self.bSkipLuaSplash = false
  if self.bSkipAnim and not self.bSkipLuaSplash then
    self.splashAnimTimer = _SP.DeclarationUtil:LuaTimerEvent()
    self.splashAnimTimer:Bind(self, self.SetSplashAnimTimerOver)
    local splashAnimLen = 1.0
    self.splashAnimTimer:Start(false, splashAnimLen)
  elseif self.bSkipLuaSplash then
    _SP.Logger.Log("c_UMG_VersionUpdate_LogoShower:OnInitialize skip lua splash")
    self:SetSplashAnimTimerOver()
  end
  local setting_val = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  self:SwitchLogoByLanguage(setting_val)
end

function c_UMG_VersionUpdate_LogoShower:OnUnInitialize()
  _SP.Logger.Log("c_UMG_VersionUpdate_LogoShower : OnUnInitialize")
  if self.bind then
    self.VersionUpdate.OnStageChanged_UI:UnRegister(self.bind)
    self.bind = nil
  end
  if self.OnSplashAnimTick then
    self.ParentSubModule.SubSystems.StartUpDev.OnSplashAnimTick:UnRegister(self.OnSplashAnimTick)
    self.OnSplashAnimTick = nil
  end
  if nil ~= self.splashAnimTimer then
    self.splashAnimTimer:UnBind()
    self.splashAnimTimer:Reset()
    self.splashAnimTimer = nil
  end
  for _, v in pairs(self.loadHandleTable) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.loadHandleTable = {}
end

function c_UMG_VersionUpdate_LogoShower:OnShow()
end

function c_UMG_VersionUpdate_LogoShower:OnReceiveStages(stages)
  if stages == UIStage.Main then
    _SP.Logger.Log("c_UMG_VersionUpdate_LogoShower : OnReceiveStages : stages == UIStage.Main")
    self.ViewModel:OpenWidget("UMG_VersionUpdate_MainWidget")
    self.ViewModel:CloseWidget("UMG_VersionUpdate_LogoShower")
  end
end

function c_UMG_VersionUpdate_LogoShower:OnReceiveTick(DeltaTime)
  if self.splashAnimTimer then
    self.splashAnimTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_VersionUpdate_LogoShower:OnHidden()
  _SP.Logger.Log("c_UMG_VersionUpdate_LogoShower:OnHidden")
end

function c_UMG_VersionUpdate_LogoShower:Common_In_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_VersionUpdate_LogoShower:Common_In_OnAnimationEnd")
  self:SetSplashAnimTimerOver()
end

function c_UMG_VersionUpdate_LogoShower:SetSplashAnimTimerOver()
  _SP.Logger.Log("c_UMG_VersionUpdate_LogoShower : SetSplashAnimTimerOver")
  self.ParentSubModule.SubSystems.VersionUpdate.IsGameLogoAnimEnd = true
end

function c_UMG_VersionUpdate_LogoShower:SwitchLogoByLanguage(language)
  local imgCorpLogo = self.WidgetBP.Image_Logo
  local imgHealthWarn = self.WidgetBP.Image_Logo_1
  local imgGameLogo = self.WidgetBP.Image_GameName
  local txtWarningTitle = self.WidgetBP.txtWarningTitle
  local txtWarningContent = self.WidgetBP.txtWarningContent
  imgHealthWarn:SetVisibility(UE.ESlateVisibility.Hidden)
  txtWarningTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000028))
  txtWarningContent:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000029))
  local langSetting = _SP.VersionUpdateManager.Resource.ResourceConfig.SplashConfigs[language]
  langSetting = langSetting or _SP.VersionUpdateManager.Resource.ResourceConfig.EnSplashSetting
  local cnLangSetting = {}
  cnLangSetting = _SP.VersionUpdateManager.Resource.ResourceConfig.ZhSplashSetting
  local enLangSetting = {}
  enLangSetting = _SP.VersionUpdateManager.Resource.ResourceConfig.EnSplashSetting
  if nil ~= langSetting then
    local healthHandle, healthObject = _SP.LoadManager:SyncLoadAsset(langSetting.TexHealthTips, "SplashHealth")
    if healthObject then
      self.loadHandleTable[#self.loadHandleTable + 1] = healthHandle
      imgHealthWarn:SetBrushFromTexture(healthObject, true)
    end
    local gameHandle, gameObject = _SP.LoadManager:SyncLoadAsset(langSetting.TexGameLogo, "SplashGame")
    if gameObject then
      self.loadHandleTable[#self.loadHandleTable + 1] = gameHandle
      imgGameLogo:SetBrushFromTexture(gameObject, false)
    end
    local regionSetting
    if _SP.CPPUtil.IsCNRegion() then
      regionSetting = cnLangSetting
    else
      regionSetting = enLangSetting
    end
    local corpHandle, corpObject = _SP.LoadManager:SyncLoadAsset(regionSetting.TexCorpLogo, "SplashCorp")
    if corpObject then
      self.loadHandleTable[#self.loadHandleTable + 1] = corpHandle
      imgCorpLogo:SetBrushFromTexture(corpObject, true)
    end
  else
    _SP.Logger.LogError("c_UMG_VersionUpdate_LogoShower:SwitchLogoByLanguage invalid lang: " .. tostring(language))
  end
end

function c_UMG_VersionUpdate_LogoShower:ShowAllWidgets()
  local imgCorpLogo = self.WidgetBP.Image_Logo
  local imgHealthWarn = self.WidgetBP.Image_Logo_1
  local imgGameLogo = self.WidgetBP.Image_GameName
  local txtWarningTitle = self.WidgetBP.txtWarningTitle
  local txtWarningContent = self.WidgetBP.txtWarningContent
  local panelGRAC = self.WidgetBP.Panel_GRAC
  imgGameLogo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  txtWarningTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  txtWarningContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if not _SP.CPPUtil.IsCNRegion() and self:IsKoreanLanguage() then
    panelGRAC:SetVisibility(UE.ESlateVisibility.Visible)
  end
end

return c_UMG_VersionUpdate_LogoShower
