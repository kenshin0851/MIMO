function rx_bits = receive_signal_mmse(y, H, M, Nt,SNR)
    % receive_signal: ZF 검출 및 복조 함수
    % y: 수신 신호 벡터 [Nr x 1]
    % H: 채널 행렬 [Nr x Nt]
    % M: 변조 차수
    % Nt: 송신 안테나 수

    % 신호 추정
    W_zf = inv(H'*H+ eye(Nt)/SNR)*H';
    x_hat = W_zf * y;

    % 추정된 신호를 비트로 바꿈
    k = log2(M);
    rx_bits = zeros(Nt, k);

    if M == 4 % QPSK
        %조건문을 이용한 방식
        % Real part
        rx_bits(:, 2) = real(x_hat) < 0;
        % Imaginary part
        rx_bits(:, 1) = imag(x_hat) < 0;
    end
end