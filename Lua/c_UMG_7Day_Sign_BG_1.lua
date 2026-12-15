local c_UMG_7Day_Sign_BG_1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_7Day_Sign_BG_1:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SIASystem = self:GetSubModuleSystem("SignInActivityUI")
end

function c_UMG_7Day_Sign_BG_1:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.BindActivityPageChanged then
    self.SIASystem:UnRegisterActivityPageChangedDelegate(self.BindActivityPageChanged)
    self.BindActivityPageChanged = nil
  end
end

function c_UMG_7Day_Sign_BG_1:OnShow()
  if self.BindActivityPageChanged == nil then
    self.BindActivityPageChanged = self.SIASystem:RegisterActivityPageChangedDelegate(self, self.OnActivityPageChanged)
  end
  local WidgetInfo = self.SIASystem:GetSignWidgetInfo()
  if nil == WidgetInfo then
    return
  end
  local Motive = self.WidgetBP.UMG_SignIn_Activity_Motive
  if nil ~= Motive then
    local LocIDs = self.ParentSubModule.SubModuleConfig.LocIDs
    Motive:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Motive.Text_Motive:SetText(_SP.MultiLanguageManager:GetLanguageTransData(LocIDs.MotiveTextFirst) .. "  " .. _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.MotiveTextSecond))
  end
  self:_InitText(WidgetInfo)
  local BGImageName = WidgetInfo.BGImageName
  if _SP.SPUtil.IsNullOrEmpty(BGImageName) then
    return
  end
  if nil == self.WidgetBP or nil == self.WidgetBP.Image_BG then
    _SP.Logger.LogWarn("c_UMG_7Day_Sign_BG_1:OnShow skip bg image load, WidgetName:%s has no Image_BG, BGImageName:%s", tostring(self.WidgetName), tostring(BGImageName))
    return
  end
  local OriginalString = self.ParentSubModule.SubModuleConfig.ImagePath
  if _SP.SPUtil.IsNullOrEmpty(OriginalString) then
    return
  end
  local BGPath = string.gsub(OriginalString, "{0}", BGImageName)
  if not _SP.SPUtil.IsNullOrEmpty(BGPath) and _SP.LoadManager:IsValid(BGPath) == true then
    self.IconLoader:LoadIcon(BGPath, self, self.OnLoadIcon)
  end
end

function c_UMG_7Day_Sign_BG_1:OnHidden()
  if self.BindActivityPageChanged ~= nil then
    self.SIASystem:UnRegisterActivityPageChangedDelegate(self.BindActivityPageChanged)
    self.BindActivityPageChanged = nil
  end
end

function c_UMG_7Day_Sign_BG_1:OnLoadIcon(Texture)
  if nil == Texture then
    return
  end
  if nil == self.WidgetBP or nil == self.WidgetBP.Image_BG then
    return
  end
  self.WidgetBinding.Image_BG_SetBrushFromTexture = Texture
end

function c_UMG_7Day_Sign_BG_1:OnActivityPageChanged(bToStart)
  if self.WidgetBP == nil or not self.WidgetBP:IsValid() then
    return
  end
  if nil == self.WidgetBP.Change then
    return
  end
  self:_UpdatePageDesc(bToStart)
end

function c_UMG_7Day_Sign_BG_1:_UpdatePageDesc(bToStart)
  local SIASystem = self:GetSubModuleSystem("SignInActivityUI")
  if nil == SIASystem then
    return
  end
  local WidgetInfo = SIASystem:GetSignWidgetInfo()
  local FirstPageDescList = WidgetInfo.FirstPageDesc or {}
  local SecondPageDescList = WidgetInfo.SecondPageDesc or {}
  local TipsPanel = self.WidgetBP.SignIn_Activity_Tips
  local TipsText1 = TipsPanel.Tips_Text1
  local TipsText2 = TipsPanel.Tips_Text2
  local Panel_Priority = TipsPanel.Panel_Priority
  if nil == TipsText1 or nil == TipsText2 or nil == Panel_Priority then
    return
  end
  local CurDescList
  if bToStart then
    CurDescList = FirstPageDescList
  else
    CurDescList = SecondPageDescList
  end
  if #CurDescList <= 0 then
    TipsPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn("c_UMG_7Day_Sign_BG_1:_UpdatePageDesc, CurDescList empty, hide tips panel")
    return
  end
  TipsPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Panel_Priority:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if bToStart then
    TipsText1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurDescList[1]))
    TipsText2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurDescList[2]))
  else
    TipsText1:SetText("")
    TipsText2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurDescList[1]))
  end
  if "" == TipsText1:GetText() or nil == TipsText1:GetText() then
    Panel_Priority:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Panel_Priority:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  TipsPanel:PlayAnimation(TipsPanel.Common_In)
end

function c_UMG_7Day_Sign_BG_1:_InitText(InWidgetInfo)
  local TipsPanel = self.WidgetBP.SignIn_Activity_Tips
  local TipsText1 = TipsPanel.Tips_Text1
  local TipsText2 = TipsPanel.Tips_Text2
  local FirstPageDescList = InWidgetInfo.FirstPageDesc or {}
  if TipsPanel and TipsText1 and TipsText2 and FirstPageDescList then
    TipsText1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(FirstPageDescList[1]))
    TipsText2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(FirstPageDescList[2]))
  end
end

return c_UMG_7Day_Sign_BG_1
