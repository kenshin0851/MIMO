clear all; close all; clc;

%% [1] 시뮬레이션 환경 설정 (과제 요구사항 준수)
Nt = 2;             % 송신 안테나 수
Nr = 2;             % 수신 안테나 수
M = 16;             % 변조 방식: 16-QAM
k = log2(M);        % 심볼당 비트 수 (4 bits)
SNR_dB = -5:5:30;   % SNR 범위: -5dB ~ 30dB (5dB 간격)
max_bits = 1e6;     % 최소 시행 횟수: 10^5 bits 이상

BER = zeros(1, length(SNR_dB));

fprintf('=== MIMO ZF 16-QAM 시뮬레이션 시작 ===\n');
fprintf('설정: %dx%d MIMO, 16-QAM (Gray Coding)\n', Nt, Nr);

%% [2] SNR 루프 실행
for snr_idx = 1:length(SNR_dB)
    total_bit_errors = 0;
    num_iterations = ceil(max_bits / (Nt * k)); % 안테나 및 변조 고려한 반복 횟수
    
    % 노이즈 분산 계산 (정규화된 송신 전력 기준)
    % 16-QAM의 평균 전력을 1로 맞췄으므로 아래 수식 사용
    noise_var = Nt / (10^(SNR_dB(snr_idx)/10)); 
    
    for iter = 1:num_iterations
        % --- (1) 송신부: 비트 생성 및 16-QAM 심볼화 ---
        tx_bits = randi([0 1], Nt, k);
        
        % 수동 Gray Mapping (Add-on 미사용)
        % b1, b2 -> Imag / b3, b4 -> Real
        re_val = (2*tx_bits(:,3)-1) .* (3-2*tx_bits(:,4));
        im_val = (2*tx_bits(:,1)-1) .* (3-2*tx_bits(:,2));
        tx_symbols = (1/sqrt(10)) * (re_val + 1j*im_val); % 전력 정규화

        % --- (2) 채널: Rayleigh Fading & AWGN ---
        H = (randn(Nr, Nt) + 1j*randn(Nr, Nt)) / sqrt(2);
        n = sqrt(noise_var/2) * (randn(Nr, 1) + 1j*randn(Nr, 1));
        y = H * tx_symbols + n;

        % --- (3) 수신부: Zero-Forcing Detection ---
        W_zf = pinv(H);
        x_hat = W_zf * y;

        % --- (4) 복조: 16-QAM 수동 Slicing (Gray 역산) ---
        rx_bits = zeros(Nt, k);
        x_hat_scaled = x_hat * sqrt(10); % 정규화 해제
        
        % Real part 복원 (bits 3 & 4)
        re_hat = real(x_hat_scaled);
        rx_bits(:, 3) = re_hat > 0;
        rx_bits(:, 4) = abs(re_hat) < 2;
        
        % Imag part 복원 (bits 1 & 2)
        im_hat = imag(x_hat_scaled);
        rx_bits(:, 1) = im_hat > 0;
        rx_bits(:, 2) = abs(im_hat) < 2;

        % --- (5) 에러 평가 ---
        total_bit_errors = total_bit_errors + sum(sum(tx_bits ~= rx_bits));
    end
    
    % 최종 BER 계산
    BER(snr_idx) = total_bit_errors / (num_iterations * Nt * k);
    fprintf('SNR: %2d dB | BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

%% [3] 결과 시각화
figure;
semilogy(SNR_dB, BER, 'b-s', 'LineWidth', 2, 'MarkerSize', 7, 'MarkerFaceColor', 'b');
grid on;
xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');
title(['MIMO ZF 16-QAM Performance (', num2str(Nt), 'x', num2str(Nr), ')']);
axis([min(SNR_dB) max(SNR_dB) 1e-5 1]);

% 결과값 표 출력 (PPT 작성용)
disp(' ');
disp('--- 시뮬레이션 결과 데이터 ---');
disp(table(SNR_dB', BER', 'VariableNames', {'SNR_dB', 'BER'}));