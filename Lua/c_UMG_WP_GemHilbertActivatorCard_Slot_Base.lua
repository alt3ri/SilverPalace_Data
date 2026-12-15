local c_UMG_WP_GemHilbertActivatorCard_Slot_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Highlight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_GemHilbertActivatorCard_Slot_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_GemHilbertActivatorCard_Slot_Base
