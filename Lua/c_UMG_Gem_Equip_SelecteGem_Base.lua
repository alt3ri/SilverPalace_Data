local c_UMG_Gem_Equip_SelecteGem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip_SelecteGem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GemLimitTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamCostTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CheckAllGem = _SP.CommonDefine.WidgetLuaBindingType.FText,
    KeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnFilterVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DragHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HandleKey_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Checkbox_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:OnShow Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Btn_CheckOutInfo_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Btn_CheckOutInfo_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Button_Filter_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Button_Filter_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Button_Filter_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Button_Filter_OnHovered Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Button_Filter_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Button_Filter_OnUnhovered Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Btn_DragHover_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Btn_DragHover_OnHovered Please override this function on Controller")
end

function c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Btn_DragHover_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_SelecteGem_Base:BindEvent_Btn_DragHover_OnUnhovered Please override this function on Controller")
end

return c_UMG_Gem_Equip_SelecteGem_Base
