function rx_bits = receive_signal_zf_sic_no_ordering(y, H, M, Nt)
    % y: 수신 신호, H: 채널 행렬, M: 변조 차수, Nt: 송신 안테나 수
    
    k = log2(M);
    rx_bits = zeros(Nt, k);
    
    current_y = y;
    current_H = H;
    
    % Ordering 없이 1번 안테나부터 순차적으로 처리
    for i = 1:Nt
        % --- 1. ZF Detection ---
        % 현재 남은 채널 행렬에서 첫 번째 열에 대한 ZF 가중치 추출
        W_zf = pinv(current_H);
        w = W_zf(1, :); % 첫 번째 행(즉, 현재 가장 앞 순서의 안테나) 선택
        x_hat_soft = w * current_y;
        
        % --- 2. Slicing (Hard Decision) ---
        % 변조 방식에 맞춰 비트 복조 및 심볼 복원
        if M == 4 % QPSK
            b2 = real(x_hat_soft) < 0; 
            b1 = imag(x_hat_soft) < 0;
            rx_bits(i, :) = [b1, b2];
            % 간섭 제거를 위해 다시 심볼화
            x_reconstructed = (1/sqrt(2)) * ((1-2*b2) + 1j*(1-2*b1));
            
        elseif M == 16 % 16-QAM
            temp_x = x_hat_soft * sqrt(10);
            re = real(temp_x); im = imag(temp_x);
            b3 = re > 0; b4 = abs(re) < 2;
            b1 = im > 0; b2 = abs(im) < 2;
            rx_bits(i, :) = [b1, b2, b3, b4];
            % 간섭 제거를 위해 다시 심볼화
            re_val = (2*b3-1) * (3-2*b4);
            im_val = (2*b1-1) * (3-2*b2);
            x_reconstructed = (1/sqrt(10)) * (re_val + 1j*im_val);
        end
        
        % --- 3. Interference Cancellation (간섭 제거) ---
        % 수신 신호에서 현재 검출된 안테나의 성분을 제거
        current_y = current_y - current_H(:, 1) * x_reconstructed;
        
        % --- 4. Deflation (채널 행렬 업데이트) ---
        % 이미 검출된 안테나의 열을 채널 행렬에서 삭제
        current_H(:, 1) = [];
    end
end