%% MIMO ZF Simulation - Main Script
clear all; close all; clc;

% --- [설정부] 안테나 및 변조 설정 ---
Nt = 3;             % 송신 안테나 수
Nr = 3;             % 수신 안테나 수
M = 4;              % 변조 차수 (4: QPSK, 16: 16QAM)
k = log2(M);        % 심볼당 비트 수
SNR_dB = -5:5:30;   % 시뮬레이션할 SNR 범위
max_trials = 1e6;   % SNR 포인트당 반복 횟수 (정밀도를 위해 조절 가능)

BER = zeros(1, length(SNR_dB));

fprintf('시뮬레이션 시작: %dx%d MIMO, ZF\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal(y, H, M, Nt);
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

% --- [결과 출력] ---
figure;
semilogy(SNR_dB, BER,'LineWidth', 2, 'MarkerSize', 8);
grid on;
xlabel('Average SNR per bit (E_b/N_0) [dB]');
ylabel('Bit Error Rate (BER)');
axis([min(SNR_dB) max(SNR_dB) 1e-5 1]);
hold on




fprintf('시뮬레이션 시작: %dx%d MIMO, MMSE\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal_mmse(y, H, M, Nt,10^(SNR_dB(snr_idx)/10));
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

semilogy(SNR_dB, BER, 'LineWidth', 2, 'MarkerSize', 8);



fprintf('시뮬레이션 시작: %dx%d MIMO, ZF_SIC\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal_zf_sic_column_no_order(y, H, M, Nt);
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

semilogy(SNR_dB, BER,'LineWidth', 2, 'MarkerSize', 8);

fprintf('시뮬레이션 시작: %dx%d MIMO, MMSE_SIC\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal_mmse_sic_no_ordering(y, H, M, Nt,10^(SNR_dB(snr_idx)/10));
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

semilogy(SNR_dB, BER,'LineWidth', 2, 'MarkerSize', 8);

fprintf('시뮬레이션 시작: %dx%d MIMO, ZF_SIC_order\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal_zf_sic_ordering(y, H, M, Nt);
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

semilogy(SNR_dB, BER,'LineWidth', 2, 'MarkerSize', 8);

fprintf('시뮬레이션 시작: %dx%d MIMO, MMSE_SIC_order\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal_mmse_sic_ordering(y, H, M, Nt,10^(SNR_dB(snr_idx)/10));
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

semilogy(SNR_dB, BER,'LineWidth', 2, 'MarkerSize', 8);

fprintf('시뮬레이션 시작: %dx%d MIMO, ML\n', Nt, Nr);

% --- [실행부] SNR 루프 ---
for snr_idx = 1:length(SNR_dB)
    total_errors = 0;
    noise_var = 1 / (10^(SNR_dB(snr_idx)/10)); % SNR에 따른 노이즈 분산 결정
    
    for trial = 1:max_trials
        % 1. 심볼화 (Symbolization)
        tx_bits = randi([0 1], Nt, k);
        tx_symbols = symbolize_bits(tx_bits, M);
        
        % 2. 보내기 (Transmission & Channel)
        [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var);
        
        % 3. 받기 (Detection & Demodulation)
        rx_bits = receive_signal_ml(y, H, M, Nt);
        
        % 4. 평가 (Evaluation)
        num_errors = sum(sum(tx_bits ~= rx_bits));
        total_errors = total_errors + num_errors;
    end
    
    % 비트 에러율(BER) 계산
    BER(snr_idx) = total_errors / (max_trials * Nt * k);
    fprintf('SNR %d dB 완료... BER: %e\n', SNR_dB(snr_idx), BER(snr_idx));
end

semilogy(SNR_dB, BER,'LineWidth', 2, 'MarkerSize', 8);


legend('ZF','MMSE','ZF-SIC','MMSE-SIC','ZF-SIC-ordering','MMSE-SIC-ordering','ML', 'Location', 'southwest', 'FontSize', 11);

