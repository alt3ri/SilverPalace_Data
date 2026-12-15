local c_UMG_BW_IIUI_CrosshairPanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_CrosshairPanel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Crosshair_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Crosshair_SPRichTextBlock_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_CrosshairPanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_CrosshairPanel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_CrosshairPanel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_CrosshairPanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_CrosshairPanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_IIUI_CrosshairPanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_CrosshairPanel_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BW_IIUI_CrosshairPanel_Base
