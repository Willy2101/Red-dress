class_name DayDialogues
extends RefCounted

const NPC_DIALOGUES := {
	"npc_chi_tu": {
		"map3_day1": [
			{"speaker": "Chị Tư (Tổ trưởng — Áo xanh ngọc)", "text": "Chào quản lý mới hen! Tụi chị bên tổ may làm quen tay hết trơn rồi. Cháu cứ đi kiểm kê máy móc thoải mái, có điều xưởng cũ hay cúp điện ngang hông lắm, nhớ ngó bảng sơ đồ điện treo trên tường sẵn đi."},
		],
		"map3_day2": [
			{"speaker": "Chị Tư (Tổ trưởng)", "text": "Sáng nay mấy đứa thợ mới cứ xầm xì ngại tăng ca tối hoài à cháu Sang. Chắc tại xưởng mình hồi trước hay cúp điện tối thui nên tụi nhỏ yếu bóng vía thôi."},
		],
		"map3_day3_afternoon": [
			{"speaker": "Chị Tư (Tổ trưởng — Giọng gấp gáp)", "text": "Trời Bến Lức chuyển mây đen thui rồi Sang ơi! Chị cho tổ may dọn sớm về trước đây, tối nay cháu trực ca đêm nhớ đóng kỹ cửa sổ Hành lang Kính kẻo gió tạt nghe!"},
		],
	},
	"npc_co_ba": {
		"map3_day1": [
			{"speaker": "Cô Ba (Vệ sinh — Áo bà ba mận)", "text": "Chào cậu Sang mới về xưởng nha! Nền gạch bông này tuy cũ chứ cô lau sáng bóng mỗi bữa. Mà cậu đi kiểm kho nhớ đừng đụng mấy thùng vải cũ góc trong bụi dữ lắm."},
		],
		"map3_day2": [
			{"speaker": "Cô Ba (Vệ sinh)", "text": "Cháu Sang nè, mấy bữa nay cô quét dọc góc tủ cũ cứ thấy vương mấy sợi chỉ đỏ sẫm lạ lắm... Mà tổ may tuần này đâu có cắt vải màu đỏ đó đâu ta?"},
		],
		"map3_day3_afternoon": [
			{"speaker": "Cô Ba (Vệ sinh — Nét mặt lo âu)", "text": "Cô quét nốt sảnh rồi về sớm đây cháu ơi, tự dưng bữa nay trời lạnh xương sống sao đó. Chú Bảy cũng xin nghỉ rồi, tối nay cháu ở lại ráng cẩn thận giữ mình nghe cháu!"},
		],
	},
	"npc_sen_lei": {
		"map3_day1": [
			{"speaker": "Anh Sen Lei", "text": "Chào cậu quản lý! Vợ chồng tui làm may ở Bến Lức lâu năm rồi, xưởng này hồi đổi chủ mới thấy yên ổn làm ăn được lắm. Có cần kiểm máy nào cậu cứ nói tui."},
		],
		"map3_day2": [
			{"speaker": "Anh Sen Lei (Hạ giọng)", "text": "Cậu Sang nè, hồi năm 2002 thời chủ cũ xưởng này từng có chuyện buồn phải đóng cửa một dạo lâu lắm. Tụi tui làm công ăn lương chỉ lo may vá cho qua ngày thôi."},
		],
		"map3_day3_afternoon": [
			{"speaker": "Anh Sen Lei", "text": "Gió nổi lớn quá cậu Sang ơi, tụi tui thu xếp máy móc về trước kẻo mưa ngập đường. Chúc cậu đêm nay trực xưởng bình an vô sự nghe!"},
		],
	},
	"npc_su_an": {
		"map3_day1": [
			{"speaker": "Chị Su Ân (Cài trâm)", "text": "Trời Bến Lức mùa này chiều hay mưa lớn bất chợt lắm cậu Sang, mới vô làm nhớ giữ sức khỏe nghe."},
		],
		"map3_day2": [
			{"speaker": "Chị Su Ân", "text": "Hồi sáng thấy mặt Chú Bảy trắng bệch mà tui hết hồn luôn... Cậu Sang đi ngang hỏi thăm coi chú có cần uống miếng nước gừng ấm không."},
		],
		"map3_day3_afternoon": [
			{"speaker": "Chị Su Ân", "text": "Sấm chớp ngoài sông Vàm Cỏ kéo tới rồi cậu ơi. Cậu nhớ kiểm tra kỹ đèn pin với Phòng Điện trước khi trời sập tối nha."},
		],
	},
}


static func get_npc_dialogue(npc_id: String, chapter: String) -> Array:
	if not NPC_DIALOGUES.has(npc_id):
		return []
	var by_day: Dictionary = NPC_DIALOGUES[npc_id]
	if by_day.has(chapter):
		return (by_day[chapter] as Array).duplicate(true)
	return (by_day.get("map3_day1", []) as Array).duplicate(true)
