function [y, H] = transmit_signal(tx_symbols, Nt, Nr, noise_var)
    % transmit_signal: 채널 통과 및 노이즈 추가 함수
    % tx_symbols: [Nt x 1] 송신 심볼 벡터
    % Nt: 송신 안테나 수, Nr: 수신 안테나 수
    % noise_var: 노이즈 분산 (SNR에 의해 결정됨)

    % H생성
    H = (randn(Nr, Nt) + 1j*randn(Nr, Nt)) / sqrt(2);

    % 수신 안테나 수에 맞는 노이즈 생성
    n = sqrt(noise_var/2) * (randn(Nr, 1) + 1j*randn(Nr, 1));

    % 수신 신호 생성
    y = H * tx_symbols + n;
end