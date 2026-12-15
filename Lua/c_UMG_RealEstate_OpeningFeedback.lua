local c_UMG_RealEstate_OpeningFeedback = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_RealEstate_OpeningFeedback:OnInitialize()
  self.HouseInfoWidgetSystem = self.ParentSubModule:GetSubModuleSystem("HouseInfoWidgetSystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self.HouseIcons = {}
  self.IconLoadHandle = nil
end

function c_UMG_RealEstate_OpeningFeedback:OnUnInitialize()
  self.HouseIcons = {}
  if self.IconLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.IconLoadHandle)
    self.IconLoadHandle = nil
  end
end

function c_UMG_RealEstate_OpeningFeedback:OnShow()
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData() or {}
  if HouseBuyData.BusinessName ~= nil then
    if self.WidgetBP.Switch_Txt_Color then
      self.WidgetBP.Switch_Txt_Color:SetActiveWidgetIndex(0)
    end
    self.WidgetBP.Txt_Position:SetText(_SP.MultiLanguageManager:GetLanguageTransData(HouseBuyData.BusinessName))
    local OpeningTips = _SP.MultiLanguageManager:GetLanguageTransData(1920100079)
    if self.WidgetBP.Txt_Price_Success then
      self.WidgetBP.Txt_Price_Success:SetText(OpeningTips)
    else
      self.WidgetBP.Txt_Price_Describe:SetText(OpeningTips)
    end
  end
  local IconPath, LevelText = self:GetHouseIconInfo()
  if self.IconLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.IconLoadHandle)
    self.IconLoadHandle = nil
  end
  if nil ~= IconPath then
    self.IconLoadHandle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadHouseIcon, {
      self.WidgetBP.Img_House_Icon,
      IconPath
    })
  end
  self.WidgetBP.Txt_Tittle_Lv:SetText(LevelText)
end

function c_UMG_RealEstate_OpeningFeedback:OnHidden()
end

function c_UMG_RealEstate_OpeningFeedback:OnLoadHouseIcon(DelegateID, Image, Widget, IconPath, ErrorCode)
  _SP.LoadManager:ReleaseLoadHandle(DelegateID)
  if DelegateID == self.IconLoadHandle then
    self.IconLoadHandle = nil
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_RealEstate_OpeningFeedback:OnLoadHouseIcon load failed, IconPath=%s, ErrorCode=%s", tostring(IconPath), tostring(ErrorCode))
    return
  end
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  else
    _SP.Logger.LogError("c_UMG_RealEstate_OpeningFeedback:OnLoadHouseIcon Image or Widget is nil, IconPath=%s", tostring(IconPath))
  end
end

function c_UMG_RealEstate_OpeningFeedback:GetHouseIconInfo()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseData = self.HouseModule:GetHouseV2Data(HouseID)
  local IconPath = self.HouseInfoWidgetSystem:GetHouseIconPath()
  local LevelText = string.format("%s%s", _SP.MultiLanguageManager:GetLanguageTransData(1920100081), HouseData.Level)
  return IconPath, LevelText
end

return c_UMG_RealEstate_OpeningFeedback
