local c_UMG_Common_ItemToolTip_TimedItem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemToolTip_TimedItem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CDTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_Common_ItemToolTip_TimedItem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemToolTip_TimedItem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ItemToolTip_TimedItem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemToolTip_TimedItem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ItemToolTip_TimedItem_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ItemToolTip_TimedItem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ItemToolTip_TimedItem_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_ItemToolTip_TimedItem_Base
