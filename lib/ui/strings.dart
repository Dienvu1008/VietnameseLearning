/// All user-facing text. Vietnamese, short and friendly. Kept in one place so a
/// later localisation step has a single source.
abstract final class S {
  static const appTitle = 'Học Tiếng Việt';

  static String stepOf(int n, int total) => 'Bước $n trên $total';
  static String pictureOf(String text) => 'Hình $text';

  // Mode selection
  static const chooseTitle = 'Con muốn học gì?';
  static const preschoolTitle = 'Chuẩn bị vào lớp 1';
  static const preschoolSubtitle = 'Làm quen chữ cái và âm';
  static const grade1Title = 'Học lớp 1';
  static const grade1Subtitle = 'Học vần, đọc và viết';

  // Home
  static const lessons = 'Bài học';
  static const lessonLabel = 'Bài';
  static const continueLearning = 'Học tiếp';
  static const lessonNotStarted = 'Chưa học';
  static const lessonInProgress = 'Đang học';
  static const lessonCompleted = 'Đã học xong';
  static const changeMode = 'Đổi chế độ';
  static const parents = 'Phụ huynh';
  static const noLessons = 'Chưa có bài học cho chế độ này.';
  static const retry = 'Thử lại';
  static const loadError = 'Không mở được nội dung. Hãy thử mở lại ứng dụng.';

  // Lesson
  static const learnStage = 'Học';
  static const practiceStage = 'Luyện tập';
  static const readStage = 'Đọc';
  static const next = 'Tiếp';
  static const back = 'Quay lại';
  static const done = 'Xong rồi';
  static const finish = 'Hoàn thành';
  static const listen = 'Nghe';
  static const listenAgain = 'Nghe lại';
  static const watchAgain = 'Xem lại';
  static const play = 'Chạy';
  static const pause = 'Dừng';
  static const slower = 'Chậm hơn';
  static const faster = 'Nhanh hơn';
  static const previousStep = 'Bước trước';
  static const nextStep = 'Bước sau';
  static const tapToHear = 'Chạm vào chữ để xem cách ghép';
  static const computerVoice = 'Giọng đọc của máy';
  static const noSoundYet = 'Bài này chưa có giọng đọc thật';
  static const lessonDoneTitle = 'Hoan hô! Con đã học xong bài';
  static const reviewBannerTitle = 'Ôn lại một chút nhé';
  static const reviewStart = 'Ôn tập';
  static const reviewDoneTitle = 'Hoan hô! Con đã ôn xong';
  static const lessonDoneBody = 'Con luyện thêm để nhớ lâu hơn nhé.';
  static const backToLessons = 'Về danh sách bài';
  static const leaveLesson = 'Thoát bài học';
  static const leaveQuestion = 'Con muốn thoát bài học này?';
  static const stay = 'Ở lại';
  static const leave = 'Thoát';

  // Exercises
  static const check = 'Kiểm tra';
  static const tryAgain = 'Thử lại';
  static const showAnswer = 'Xem đáp án';
  static const answerIs = 'Đáp án là';
  static const typeHere = 'Gõ vào đây';
  static const clear = 'Xóa hết';
  static const undo = 'Xóa nét cuối';
  static const writeHere = 'Viết vào đây';
  static const tracePrompt = 'Dùng ngón tay hoặc bút tô theo nét mờ';
  static const selfCheckQuestion = 'Chữ của con có giống mẫu không?';
  static const selfCheckYes = 'Giống rồi';
  static const selfCheckNo = 'Chưa giống';
  static const modelAnswer = 'Chữ mẫu';
  static const matchHint = 'Chạm một hình, rồi chạm chữ đi cùng';
  static const orderHint = 'Chạm các từ theo đúng thứ tự';
  static const choiceHint = 'Chạm vào đáp án đúng';

  static const praise = [
    'Giỏi quá!',
    'Đúng rồi!',
    'Tuyệt vời!',
    'Con làm tốt lắm!',
  ];
  static const encourage = [
    'Thử lại nhé!',
    'Gần được rồi!',
    'Con nghĩ lại xem nào!',
  ];
  static const toneAlmost = 'Gần đúng rồi! Con xem lại dấu thanh nhé.';
  static const traceTooShort = 'Con tô thêm một chút nữa nhé!';
  static const traceOffGuide = 'Con thử tô sát theo nét mờ nhé!';
  static const partial = 'Có vài cặp đúng rồi! Con thử lại nhé.';
  static const incomplete = 'Con hoàn thành rồi hãy bấm kiểm tra nhé.';

  // Reading
  static const readAloud = 'Đọc to';
  static const record = 'Ghi âm';
  static const stopRecording = 'Dừng ghi';
  static const playMine = 'Nghe bài mình đọc';
  static const listenModel = 'Nghe mẫu';
  static const readWell = 'Con đọc tốt';
  static const readAgain = 'Đọc lại';
  static const recordingSaved = 'Đã lưu bài đọc trên máy này.';
  static const micDenied =
      'Ứng dụng chưa được dùng micro. Bố mẹ có thể bật micro trong Cài đặt của máy.';
  static const micMissing =
      'Không tìm thấy micro. Con vẫn có thể nghe mẫu và đọc to nhé.';
  static const micError = 'Chưa ghi âm được. Con thử lại nhé.';
  static const micUnsupported =
      'Máy này chưa hỗ trợ ghi âm. Con vẫn có thể đọc to nhé.';
  static const readingHowTo = 'Nghe mẫu, đọc to, rồi nghe lại bài mình đọc.';
  static const recordingInterrupted =
      'Ghi âm bị dừng vì ứng dụng bị gián đoạn. Con thử lại nhé.';
  static const recordingFailed = 'Không lưu được bài đọc.';

  // Parent area
  static const parentArea = 'Khu vực phụ huynh';
  static const gateTitle = 'Dành cho người lớn';
  static const gatePrompt = 'Hãy giải phép tính để vào:';
  static const gateWrong = 'Chưa đúng, thử lại nhé.';
  static const enter = 'Vào';
  static const progressTitle = 'Tiến độ học';
  static const skillsMastered = 'Đã thành thạo';
  static const skillsPracticing = 'Đang luyện';
  static const skillsLearning = 'Mới học';
  static const skillsUnseen = 'Chưa học';
  static const lessonsDone = 'Bài đã học xong';
  static const doneNotMastered =
      'Học xong một bài chưa có nghĩa là đã thành thạo. Thành thạo cần trả lời đúng nhiều lần, ở các ngày khác nhau.';
  static const reviewTitle = 'Nên ôn lại';
  static const reviewWeak = 'Cần luyện thêm';
  static const reviewDue = 'Đến lúc ôn lại';
  static const nothingToReview = 'Chưa có gợi ý ôn tập.';
  static const recordingsTitle = 'Bài đọc đã ghi âm';
  static const noRecordings = 'Chưa có bản ghi âm nào.';
  static const delete = 'Xóa';
  static const deleteAll = 'Xóa dữ liệu của bé';
  static const deleteAllWarning =
      'Việc này xóa toàn bộ tiến độ và bản ghi âm của bé trên máy này. Không thể khôi phục.';
  static const cancel = 'Hủy';
  static const writingTitle = 'Bút viết';
  static const writingBasic = 'Cơ bản';
  static const writingSketch = 'Sketch (thử nghiệm)';
  static const writingNote =
      'Bút Sketch chưa được thử trên bút cảm ứng hoặc màn hình cảm ứng thật.';
  static const licenses = 'Giấy phép phần mềm';
  static const pinTitle = 'Nhập mã PIN';
  static const pinSection = 'Mã PIN phụ huynh';
  static const pinNone =
      'Chưa đặt mã PIN. Hiện đang dùng phép tính để vào khu vực này.';
  static const pinIsSet = 'Đã đặt mã PIN.';
  static const pinSetAction = 'Đặt mã PIN';
  static const pinChange = 'Đổi mã PIN';
  static const pinRemove = 'Tắt mã PIN';
  static const pinNew = 'Mã PIN mới (4 đến 8 chữ số)';
  static const pinRepeat = 'Nhập lại mã PIN';
  static const pinMismatch = 'Hai mã chưa giống nhau.';
  static const pinInvalid = 'Mã PIN gồm 4 đến 8 chữ số.';
  static const pinSave = 'Lưu';
  static const pinForgot = 'Quên mã PIN';
  static const pinForgotWarning =
      'Nếu quên mã PIN, cách duy nhất là xóa toàn bộ tiến độ và bản ghi âm của bé rồi bắt đầu lại. Không thể khôi phục.';
  static const pinNote =
      'Mã PIN chỉ ngăn trẻ nhỏ vào khu vực này trên máy dùng chung. Nó không bảo vệ nếu người khác mở được các tệp của ứng dụng.';
  static String pinWrong(int left) =>
      'Mã PIN chưa đúng. Còn $left lần thử trước khi bị khóa tạm.';
  static String pinLocked(int seconds) =>
      'Đã thử sai nhiều lần. Hãy chờ $seconds giây.';
  static const privacyTitle = 'Quyền riêng tư';
  static const privacyBody =
      'Mọi dữ liệu học và bản ghi âm chỉ nằm trên máy này. Ứng dụng không cần mạng và không gửi giọng nói đi đâu.';
  static const contentTitle = 'Nội dung';
  static const contentDemo =
      'Bộ nội dung mẫu tự biên soạn, chưa theo sách giáo khoa nào và chưa có giọng đọc thật.';
  static const contentUnreviewed =
      'Đây là bản nháp: chưa có giáo viên dạy tiếng Việt xem lại nội dung này.';
  static const assessmentNote = 'Phần đọc chỉ so sánh chữ, không chấm phát âm.';
  static const attempts = 'lượt làm';
  static const accuracy = 'đúng';
}
