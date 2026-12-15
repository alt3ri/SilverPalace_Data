local c_UMG_BigMap_Popup_UrbanMemory_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Popup_UrbanMemory_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichTxt_UnlockContent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichTxt_UnlockTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_UrbanMemory_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_UrbanMemory_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_UrbanMemory_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_UrbanMemory_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_UrbanMemory_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Popup_UrbanMemory_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_UrbanMemory_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMap_Popup_UrbanMemory_Base
