clear all; close all; clc;

% 1. 파라미터 설정
Nt = 2;             % 송신 안테나 수
Nr = 2;             % 수신 안테나 수
SNR_dB = -5:2:30;   % SNR 범위 (dB)
max_bits = 1e5;     % 총 시뮬레이션 비트 수
BER = zeros(1, length(SNR_dB));

fprintf('MIMO ZF 시뮬레이션 시작...\n');

% 2. SNR 루프
for snr_idx = 1:length(SNR_dB)
    current_snr = SNR_dB(snr_idx);
    noise_var = Nt / (10^(current_snr/10)); % 노이즈 분산 결정 (Es=1 기준)
    
    total_bit_errors = 0;
    num_iterations = max_bits / (Nt * 2); % QPSK는 심볼당 2비트
    
    for iter = 1:num_iterations
        % --- 송신부 (Transmitter) ---
        % 랜덤 비트 생성 (0 또는 1)
        bits = randi([0 1], Nt, 2); 
        
        % QPSK 변조 (Gray Coding 적용)
        % 00->1+j, 01->-1+j, 11->-1-j, 10->1-j
        x = (1/sqrt(2)) * ((1 - 2*bits(:,2)) + 1j*(1 - 2*bits(:,1)));
        
        % --- 채널 (Channel) ---
        % Rayleigh 페이딩 채널 생성
        H = (randn(Nr, Nt) + 1j*randn(Nr, Nt)) / sqrt(2);
        
        % AWGN 노이즈 생성
        n = sqrt(noise_var/2) * (randn(Nr, 1) + 1j*randn(Nr, 1));
        
        % 수신 신호 모델: y = Hx + n
        y = H * x + n;
        
        % --- 수신부 (ZF Detection) ---
        % ZF 가중치 행렬 W = inv(H' * H) * H' = pinv(H)
        W_zf = pinv(H);
        x_hat = W_zf * y;
        
        % --- 복조 (Demodulation) ---
        % Hard Decision (Slicing)
        decoded_bits = zeros(Nt, 2);
        decoded_bits(:,1) = real(x_hat) < 0; % Imaginary part decision (1st bit)
        decoded_bits(:,2) = imag(x_hat) < 0; % Real part decision (2nd bit)
        % 주의: 위 Gray Mapping 방식에 맞춰 비교 수행
        decoded_bits(:,1) = imag(x_hat) < 0;
        decoded_bits(:,2) = real(x_hat) < 0;

        % 에러 계산
        total_bit_errors = total_bit_errors + sum(sum(bits ~= decoded_bits));
    end
    
    % BER 계산
    BER(snr_idx) = total_bit_errors / max_bits;
    fprintf('SNR: %d dB 완료 (BER: %e)\n', current_snr, BER(snr_idx));
end

%3. 결과 그래프 출력
figure;
semilogy(SNR_dB, BER, 'b-o', 'LineWidth', 2);
grid on;
xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');
title(['MIMO Zero-Forcing Detection (', num2str(Nt), 'x', num2str(Nr), ' QPSK)']);
axis([min(SNR_dB) max(SNR_dB) 1e-5 1]);