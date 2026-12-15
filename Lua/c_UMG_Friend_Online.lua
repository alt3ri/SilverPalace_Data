local c_UMG_Friend_Online = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local SECONDS_PER_MINUTE = 60
local SECONDS_PER_HOUR = 3600
local SECONDS_PER_DAY = 86400
local DAYS_PER_MONTH_DISPLAY = 30

function c_UMG_Friend_Online:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Online_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Online_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Online_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Online_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Online_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Online_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Online_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Online_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Online_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Online_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Online_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
end

function c_UMG_Friend_Online:OnUnInitialize()
end

function c_UMG_Friend_Online:OnShow()
end

function c_UMG_Friend_Online:OnHidden()
end

function c_UMG_Friend_Online:FormatView(Params)
  if type(Params) ~= "table" or "table" ~= type(Params.Data) then
    _SP.Logger.LogWarn("[c_UMG_Friend_Online:FormatView] Params/Data invalid")
    return
  end
  local Data = Params.Data
  local bOnline = Data.bOnline == true
  self:UpdateOnlineColor(bOnline)
  if bOnline then
    self:SetWidgetLuaBindingLocalizedText("Text_Online_Text", 1011200060)
  else
    local LastOnlineTime = Data.LastOnlineTime
    if type(LastOnlineTime) ~= "number" then
      LastOnlineTime = tonumber(LastOnlineTime) or 0
    end
    self:UpdateOfflineText(LastOnlineTime)
  end
end

function c_UMG_Friend_Online:UpdateOnlineColor(bOnline)
  local ImgColor = self.WidgetBP and self.WidgetBP.ImgColor
  if nil == ImgColor then
    _SP.Logger.LogWarn("[c_UMG_Friend_Online:UpdateOnlineColor] ImgColor missing")
    return
  end
  local Color = bOnline and ImgColor[1] or ImgColor[2]
  if nil == Color then
    _SP.Logger.LogWarn("[c_UMG_Friend_Online:UpdateOnlineColor] color nil, bOnline=%s", tostring(bOnline))
    return
  end
  self:SetWidgetLuaBindingValue("Img_Online_ColorAndOpacity", _SP.TypeConversion.toLuaLinearColor(Color))
end

function c_UMG_Friend_Online:UpdateOfflineText(LastOnlineTime)
  local Now = 0
  if _SP.GameTimeClockSystem and _SP.GameTimeClockSystem.GetGameServerTimeInSeconds then
    local ServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if type(ServerTime) == "number" then
      Now = ServerTime
    else
      Now = tonumber(ServerTime) or 0
    end
  end
  local Elapsed = math.max(0, Now - (LastOnlineTime or 0))
  if Elapsed < SECONDS_PER_MINUTE then
    self:SetWidgetLuaBindingLocalizedText("Text_Online_Text", 1011200061)
  elseif Elapsed < SECONDS_PER_HOUR then
    self:SetWidgetLuaBindingLocalizedText("Text_Online_Text", 1011200062, nil, math.floor(Elapsed / SECONDS_PER_MINUTE))
  elseif Elapsed < SECONDS_PER_DAY then
    self:SetWidgetLuaBindingLocalizedText("Text_Online_Text", 1011200063, nil, math.floor(Elapsed / SECONDS_PER_HOUR))
  elseif Elapsed < DAYS_PER_MONTH_DISPLAY * SECONDS_PER_DAY then
    self:SetWidgetLuaBindingLocalizedText("Text_Online_Text", 1011200064, nil, math.floor(Elapsed / SECONDS_PER_DAY))
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Online_Text", 1011200065)
  end
end

return c_UMG_Friend_Online
